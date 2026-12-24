// WallpaperLibrary.qml
// All wallpapers with thumbnail and main color, as reported by index.sh.

import QtQuick
import Quickshell
import Quickshell.Io
import qs.config
import qs.wallpaper

Scope {
    id: root

    // ---------- Color Groups ----------
    // In the order of the color wheel. "id" matches the groups in index.sh.
    readonly property var colorGroups: [
        { id: "red", name: "Red", color: "#e5534b" },
        { id: "orange", name: "Orange", color: "#ec8e3c" },
        { id: "yellow", name: "Yellow", color: "#e6c84f" },
        { id: "green", name: "Green", color: "#5fb567" },
        { id: "cyan", name: "Cyan", color: "#45b8b8" },
        { id: "blue", name: "Blue", color: "#4f8fe6" },
        { id: "purple", name: "Purple", color: "#9a6be0" },
        { id: "pink", name: "Pink", color: "#e577ad" },
        { id: "gray", name: "Gray", color: "#8d9096" }
    ]

    // ---------- Matugen Schemes ----------
    // As accepted by "matugen image --type"
    readonly property var schemes: [
        "scheme-content", "scheme-expressive", "scheme-fidelity",
        "scheme-fruit-salad", "scheme-monochrome", "scheme-neutral",
        "scheme-rainbow", "scheme-tonal-spot", "scheme-vibrant", "scheme-smart"
    ]

    // ---------- Result ----------
    // [{ path, id, name, folder, thumbnail, group, lightness, color, vivid }],
    // by path
    property var wallpapers: []
    property bool loading: true
    property string current: ""     // wallpaper on screen right now

    readonly property string folder: Config.wallpaper.folder.replace(/^~(?=\/|$)/, Quickshell.env("HOME"))
    readonly property string cacheFolder:
        (Quickshell.env("XDG_CACHE_HOME") || Quickshell.env("HOME") + "/.cache") + "/quickshell/wallpapers"

    function colorOf(group) {
        return colorGroups.find(entry => entry.id === group)?.color ?? "transparent";
    }

    // Brighter and more saturated version of a color, used to tint the bar.
    // Grays stay gray.
    function vivid(hex) {
        const base = Qt.color(hex);
        const saturation = base.hsvSaturation < 0.12
            ? base.hsvSaturation : Math.min(1, base.hsvSaturation * 1.25);
        return Qt.hsva(Math.max(0, base.hsvHue), saturation, Math.max(0.8, base.hsvValue), 1);
    }

    // Sorted by color: color wheel first, then dark to light
    function sortedByColor(list) {
        const order = {};
        colorGroups.forEach((entry, index) => order[entry.id] = index);
        return [...list].sort((a, b) =>
            order[a.group] - order[b.group] || a.lightness - b.lightness);
    }

    // ---------- Favorites ----------
    // Saved in config.json. Entries of deleted files are kept but not counted.
    readonly property var favorites: wallpapers.filter(entry => isFavorite(entry))

    function isFavorite(entry) {
        return entry !== null && Config.wallpaper.favorites.includes(entry.id);
    }

    function toggleFavorite(entry) {
        const saved = [...Config.wallpaper.favorites];
        Config.wallpaper.favorites = saved.includes(entry.id)
            ? saved.filter(id => id !== entry.id)
            : [...saved, entry.id];
    }

    // ---------- Apply ----------
    function apply(path) {
        Appearance.run(path);
        current = path;
    }

    // Saved in config.json. The colors of the wallpaper on screen are
    // generated again right away.
    function setScheme(scheme) {
        Config.wallpaper.scheme = scheme;
        if (current !== "")
            apply(current);
    }

    // ---------- Read the Index ----------
    property var pending: []

    function publish() {
        if (pending.length === 0)
            return;
        const added = pending;
        pending = [];
        wallpapers = [...wallpapers, ...added].sort((a, b) =>
            a.path < b.path ? -1 : a.path > b.path ? 1 : 0);
    }

    Process {
        id: indexer
        running: true
        command: ["bash", Quickshell.shellPath("wallpaper/index.sh"), root.folder, root.cacheFolder]
        stdout: SplitParser {
            onRead: line => {
                const [path, thumbnail, group, lightness, color] = line.split("\t");
                if (!color)
                    return;
                const parts = path.slice(root.folder.length).split("/").filter(part => part !== "");
                // "id" is read before pop() takes the file name off.
                root.pending.push({
                    path: path,
                    id: parts.join("/"),
                    name: parts.pop().replace(/\.[^.]+$/, ""),
                    folder: parts.join("/"),
                    thumbnail: thumbnail,
                    group: group,
                    lightness: Number(lightness),
                    color: color,
                    vivid: root.vivid(color)
                });
                if (!batch.running)
                    batch.start();
            }
        }
        onExited: {
            // The last lines can arrive after the exit.
            finish.start();
        }
    }

    // New images are shown in batches instead of one by one.
    Timer {
        id: batch
        interval: root.wallpapers.length === 0 ? 30 : 700
        onTriggered: root.publish()
    }

    Timer {
        id: finish
        interval: 50
        onTriggered: {
            root.publish();
            root.loading = false;
        }
    }

    // ---------- Current Wallpaper ----------
    Process {
        running: true
        command: ["awww", "query"]
        stdout: StdioCollector {
            onStreamFinished: root.current = text.match(/displaying: image: (.+)$/m)?.[1] ?? ""
        }
    }
}

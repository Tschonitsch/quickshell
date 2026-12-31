// IconIndex.qml
// Fallback lookup for app icons. Quickshell.iconPath() misses many icons on
// this system even though the files exist, so this index reads them directly
// from the hicolor and pixmaps folders.

// ---------- Imports ----------
pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
// ---------- Imports ----------

Singleton {
    // ---------- Properties ----------
    id: root

    // Icon name -> file path of the best variant
    property var paths: ({})
    // ---------- Properties ----------

    // ---------- Search Folders ----------
    readonly property var folders: {
        const home = Quickshell.env("XDG_DATA_HOME") || Quickshell.env("HOME") + "/.local/share";
        const system = Quickshell.env("XDG_DATA_DIRS") || "/usr/local/share:/usr/share";
        const out = [];
        for (const base of [home, ...system.split(":")]) {
            if (base !== "")
                out.push(base + "/icons/hicolor", base + "/pixmaps");
        }
        return out;
    }
    // ---------- Search Folders ----------

    // ---------- Resolve Icon ----------
    function source(icon) {
        if (!icon)
            return "";
        if (icon.startsWith("/"))
            return "file://" + icon;
        const themed = Quickshell.iconPath(icon, true);
        if (themed !== "")
            return themed;
        const path = root.paths[icon.replace(/\.(png|svg)$/, "")];
        return path ? "file://" + path : "";
    }
    // ---------- Resolve Icon ----------

    // ---------- Build Index ----------
    // SVG is best, otherwise the largest bitmap wins.
    function quality(path) {
        if (path.endsWith(".svg"))
            return 10000;
        const size = path.match(/\/(\d+)x\d+(?:@\d+)?\//);
        return size ? Number(size[1]) : 1;
    }

    function parse(output) {
        const found = {};
        for (const path of output.split("\n")) {
            const match = path.match(/([^\/]+)\.(?:png|svg)$/);
            if (!match)
                continue;
            const known = found[match[1]];
            if (!known || root.quality(path) > root.quality(known))
                found[match[1]] = path;
        }
        return found;
    }

    function refresh() {
        finder.running = true;
    }

    Process {
        id: finder
        property string lastOutput: ""
        // find reports missing folders on stderr, which is harmless here.
        command: ["find", "-L", ...root.folders, "-type", "f",
                  "(", "-path", "*/apps/*", "-o", "-path", "*/pixmaps/*", ")",
                  "(", "-name", "*.png", "-o", "-name", "*.svg", ")"]
        running: true
        stderr: StdioCollector {}
        stdout: StdioCollector {
            onStreamFinished: {
                // Only assign on changes, otherwise all icons reload.
                if (text === finder.lastOutput)
                    return;
                finder.lastOutput = text;
                root.paths = root.parse(text);
            }
        }
    }
    // ---------- Build Index ----------
}

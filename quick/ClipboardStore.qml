// ClipboardStore.qml
// The last copied texts, newest first. They are only kept in memory: nothing is
// written to disk, and what password managers mark as secret is left out.
// Every new copy is confirmed with a short popup, without its content.

// ---------- Imports ----------
pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import qs.config
// ---------- Imports ----------

Singleton {
    // ---------- Properties ----------
    id: store
    readonly property int maximumEntries: 30
    readonly property int maximumLength: 100000     // longer texts are left out
    property var entries: []
    property string current             // what pasting would insert, if it is a listed text
    // ---------- Properties ----------

    // ---------- What a Text is ----------
    function line(text) {
        return text.slice(0, 300).trim().replace(/\s+/g, " ");
    }

    // What to fill a color field with: #rgb, #rrggbb, rgb() and rgba(),
    // otherwise empty.
    function swatch(text) {
        const value = line(text);
        if (/^#([0-9a-f]{3}|[0-9a-f]{6})$/i.test(value))
            return value;
        const parts = value.match(/^rgba?\(\s*(\d{1,3})[\s,]+(\d{1,3})[\s,]+(\d{1,3})(?:\s*[,\/]\s*(\d*\.?\d+))?\s*\)$/i);
        if (!parts || parts.slice(1, 4).some(part => part > 255))
            return "";
        return Qt.rgba(parts[1] / 255, parts[2] / 255, parts[3] / 255, parts[4] ?? 1);
    }

    // "Link", "Color", "Path" or "Text"
    function kind(text) {
        const value = line(text);
        return /^https?:\/\/\S+$/i.test(value) ? "Link"
            : swatch(text) !== "" ? "Color"
            : /^(~|file:\/\/)?\/\S+$/.test(value) ? "Path"
            : "Text";
    }
    // ---------- What a Text is ----------

    // ---------- Access ----------
    function add(text) {
        current = text;
        if (text.trim() === "" || text.length >= maximumLength)
            return;
        entries = [text, ...entries.filter(entry => entry !== text)].slice(0, maximumEntries);
    }

    // Transient, so it is not kept in the notification center. One popup stands
    // for several copies in a row. With Do Not Disturb there is none at all.
    function announce(title) {
        if (settling.running || pause.running || Config.notifications.doNotDisturb)
            return;
        pause.restart();
        Quickshell.execDetached(["notify-send", "--app-name=Clipboard", "--icon=edit-paste",
            "--transient", "--expire-time=" + pause.interval, title]);
    }

    Timer {
        id: pause
        interval: 2000
    }

    // The watcher first reports what was copied before it started.
    Timer {
        id: settling
        interval: 1000
    }

    // The system keeps the last text by itself and reports it again later, for
    // example when Quickshell reloads. So it has to be emptied there too.
    function remove(text) {
        entries = entries.filter(entry => entry !== text);
        if (text === current)
            forget();
    }

    function clear() {
        entries = [];
        forget();
    }

    function forget() {
        current = "";
        Quickshell.execDetached(["wl-copy", "--clear"]);
    }

    // The text goes through a pipe, so it never shows up in the process list.
    function copy(text) {
        if (copier.running)
            return;
        copier.text = text;
        copier.stdinEnabled = true;
        copier.running = true;
    }

    Process {
        id: copier
        property string text
        command: ["wl-copy", "--type", "text/plain;charset=utf-8"]
        onStarted: {
            write(text);
            stdinEnabled = false;       // closes the pipe
            text = "";
        }
    }
    // ---------- Access ----------

    // ---------- Watch ----------
    // Every copied text ends with the separator \x1e. Anything else that is
    // copied arrives as an empty text, a picture as \x1f.
    Process {
        id: watcher
        running: true
        command: ["wl-paste", "--type", "text", "--watch", "sh", "-c",
            '[ "$CLIPBOARD_STATE" = data ] || { [ "$CLIPBOARD_STATE" != sensitive ] && wl-paste --list-types 2>/dev/null | grep -q "^image/" && printf "\\037"; printf "\\036"; exit 0; }; head -c "$1"; printf "\\036"; cat > /dev/null',
            "sh", String(store.maximumLength)]
        stdout: SplitParser {
            splitMarker: "\x1e"
            onRead: text => {
                if (text === "\x1f") {
                    store.current = "";
                    store.announce("Picture copied");
                    return;
                }
                store.add(text);
                if (text !== "")
                    store.announce("Copied to clipboard");
            }
        }
        onStarted: settling.restart()
        onExited: restart.start()
    }

    Timer {
        id: restart
        interval: 10000
        onTriggered: watcher.running = true
    }
    // ---------- Watch ----------
}

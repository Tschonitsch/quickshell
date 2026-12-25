// ClipboardStore.qml
// The last copied texts, newest first. They are only kept in memory: nothing is
// written to disk, and what password managers mark as secret is left out.

pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: store
    readonly property int maximumEntries: 30
    readonly property int maximumLength: 100000     // longer texts are left out
    property var entries: []
    property string current             // what pasting would insert, if it is a listed text

    // ---------- Access ----------
    function add(text) {
        current = text;
        if (text.trim() === "" || text.length >= maximumLength)
            return;
        entries = [text, ...entries.filter(entry => entry !== text)].slice(0, maximumEntries);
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

    // ---------- Watch ----------
    // Every copied text ends with the separator \x1e. Anything else that is
    // copied arrives as an empty text.
    Process {
        id: watcher
        running: true
        command: ["wl-paste", "--type", "text", "--watch", "sh", "-c",
            '[ "$CLIPBOARD_STATE" = data ] || { printf "\\036"; exit 0; }; head -c "$1"; printf "\\036"; cat > /dev/null',
            "sh", String(store.maximumLength)]
        stdout: SplitParser {
            splitMarker: "\x1e"
            onRead: text => store.add(text)
        }
        onExited: restart.start()
    }

    Timer {
        id: restart
        interval: 10000
        onTriggered: watcher.running = true
    }
}

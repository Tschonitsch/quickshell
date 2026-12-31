// GameMode.qml
// Game mode of Hyprland: no animations and no blur. The work is done by
// ~/.config/hypr/scripts/gamemode.sh, which the keybind uses as well. It creates
// or removes a flag file and reloads Hyprland, so the flag is read again after
// every reload and both ways always show the same state.

// ---------- Imports ----------
pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
// ---------- Imports ----------

Singleton {
    // ---------- Properties ----------
    id: root
    // ---------- Properties ----------

    // ---------- State ----------
    readonly property string script: Quickshell.env("HOME") + "/.config/hypr/scripts/gamemode.sh"
    readonly property string flag: (Quickshell.env("XDG_RUNTIME_DIR") || "/tmp") + "/hypr-gamemode"
    property bool active: false
    property string error
    // Set by hand, because Process.running only becomes true a moment later.
    property bool busy: false

    function refresh() {
        reader.running = true;
    }
    // ---------- State ----------

    // ---------- Toggle ----------
    // The script only knows "the other state", so it never runs twice at once.
    function toggle() {
        if (busy)
            return;
        busy = true;
        error = "";
        toggler.running = true;
    }

    Process {
        id: toggler
        command: ["bash", root.script]
        stderr: StdioCollector { id: problems }
        onExited: exitCode => {
            root.busy = false;
            if (exitCode !== 0)
                root.error = problems.text.trim().split("\n").pop() || "gamemode.sh failed (" + exitCode + ")";
            root.refresh();
        }
    }
    // ---------- Toggle ----------

    // ---------- Reading ----------
    Process {
        id: reader
        running: true
        command: ["test", "-e", root.flag]
        onExited: exitCode => root.active = exitCode === 0
    }

    Connections {
        target: Hyprland
        function onRawEvent(event) {
            if (event.name === "configreloaded")
                root.refresh();
        }
    }
    // ---------- Reading ----------
}

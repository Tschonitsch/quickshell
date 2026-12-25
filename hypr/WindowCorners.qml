// WindowCorners.qml
// Gives the windows of Hyprland the same corners as the screen frame when the
// setting changes. After a reload or a restart, Hyprland reads the setting from
// config.json by itself, see ~/.config/hypr/decoration/rounding.lua.

import QtQuick
import Quickshell
import Quickshell.Io
import qs

Scope {
    id: root
    readonly property int radius: Theme.frameRadius
    onRadiusChanged: apply()

    function apply() {
        // Still busy: onExited sends the latest value.
        if (!sender.running) {
            sender.sent = radius;
            sender.running = true;
        }
    }

    Process {
        id: sender
        property int sent: -1
        command: ["hyprctl", "eval", "hl.config({ decoration = { rounding = " + sent + " } })"]
        stdout: StdioCollector { id: answer }
        onExited: exitCode => {
            if (exitCode !== 0 || answer.text.trim() !== "ok")
                console.warn("Window corners:", answer.text.trim() || "hyprctl failed");
            if (sent !== root.radius)
                Qt.callLater(root.apply);
        }
    }
}

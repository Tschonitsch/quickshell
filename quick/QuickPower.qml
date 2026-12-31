// QuickPower.qml
// Lock, log out, restart and shut down. Each one only runs after a second
// click, like a tray icon's "Force quit": the first click turns it red and
// asks, the second confirms.

// ---------- Imports ----------
import QtQuick
import Quickshell
import qs
import qs.settings.controls
import qs.hypr
import qs.quick
// ---------- Imports ----------

Item {
    // ---------- Properties ----------
    id: power
    signal closeRequested()
    readonly property int gap: 10
    height: 60
    // ---------- Properties ----------

    // ---------- Actions ----------
    readonly property var actions: [
        { icon: "\uf023", label: "Lock" },
        { icon: "\uf08b", label: "Log out",
            command: ["hyprctl", "dispatch", "hl.dsp.exit()"] },
        { icon: "\uf021", label: "Restart", command: ["systemctl", "reboot"] },
        { icon: "\uf011", label: "Shut down", command: ["systemctl", "poweroff"] }
    ]
    property int pending: -1            // index of the action waiting for the second click

    function ask(index) {
        pending = index;
        armed.restart();
        forget.restart();
    }

    function run(action) {
        pending = -1;
        closeRequested();
        if (action.command)
            Quickshell.execDetached(action.command);
        else
            ScreenLock.lock();
    }

    // A double click must not confirm by accident.
    Timer {
        id: armed
        interval: 500
    }

    Timer {
        id: forget
        interval: 3000
        onTriggered: power.pending = -1
    }
    // ---------- Actions ----------

    // ---------- Buttons ----------
    Row {
        anchors.fill: parent
        spacing: power.gap

        Repeater {
            model: power.actions

            QuickTile {
                required property var modelData
                required property int index
                width: (power.width - 3 * power.gap) / 4
                icon: modelData.icon
                label: danger ? "Really?" : modelData.label
                danger: power.pending === index
                onClicked: {
                    if (danger) {
                        if (!armed.running)
                            power.run(modelData);
                    } else {
                        power.ask(index);
                    }
                }
            }
        }

        HoverGlide {}
    }
    // ---------- Buttons ----------
}

// QuickPower.qml
// Lock, log out, restart and shut down. Each one only runs after a second click
// on the question that replaces the buttons.

import QtQuick
import Quickshell
import qs
import qs.hypr
import qs.quick
import qs.settings.controls

Item {
    id: power
    signal closeRequested()
    readonly property int gap: 10
    height: 60

    // ---------- Actions ----------
    readonly property var actions: [
        { icon: "\uf023", label: "Lock", question: "Lock the screen?" },
        { icon: "\uf08b", label: "Log out", question: "Log out now?",
            command: ["hyprctl", "dispatch", "hl.dsp.exit()"] },
        { icon: "\uf021", label: "Restart", question: "Restart now?", command: ["systemctl", "reboot"] },
        { icon: "\uf011", label: "Shut down", question: "Shut down now?", command: ["systemctl", "poweroff"] }
    ]
    property var pending: null          // waits for the second click

    function ask(action) {
        pending = action;
        armed.restart();
        forget.restart();
    }

    function run() {
        const command = pending.command;
        pending = null;
        closeRequested();
        if (command)
            Quickshell.execDetached(command);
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
        interval: 10000
        onTriggered: power.pending = null
    }

    // ---------- Buttons ----------
    Row {
        visible: power.pending === null
        spacing: power.gap

        Repeater {
            model: power.actions

            QuickTile {
                required property var modelData
                width: (power.width - 3 * power.gap) / 4
                icon: modelData.icon
                label: modelData.label
                onClicked: power.ask(modelData)
            }
        }
    }

    // ---------- Question ----------
    Rectangle {
        visible: power.pending !== null
        anchors.fill: parent
        radius: Theme.corner(20)
        color: Theme.surface

        SettingsText {
            anchors {
                left: parent.left
                leftMargin: 16
                right: answers.left
                rightMargin: 8
                verticalCenter: parent.verticalCenter
            }
            text: power.pending?.question ?? ""
            elide: Text.ElideRight
            font.weight: Font.DemiBold
        }

        Row {
            id: answers
            anchors {
                right: parent.right
                rightMargin: 14
                verticalCenter: parent.verticalCenter
            }
            spacing: 8

            SettingsButton {
                text: "Cancel"
                onClicked: power.pending = null
            }

            SettingsButton {
                selected: true
                enabled: !armed.running
                text: power.pending?.label ?? ""
                onClicked: power.run()
            }
        }
    }
}

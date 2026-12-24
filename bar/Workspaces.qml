// Workspaces.qml
// Workspaces of one monitor: a dot each, a pill for the active one.

import QtQuick
import Quickshell
import Quickshell.Hyprland
import qs

Row {
    id: workspaces
    required property ShellScreen screen
    readonly property var monitor: Hyprland.monitorFor(screen)

    Repeater {
        model: ScriptModel {
            values: Hyprland.workspaces.values
                .filter(workspace => workspace.id > 0 && workspace.monitor === workspaces.monitor)
                .sort((a, b) => a.id - b.id)
        }

        Item {
            id: entry
            required property var modelData
            readonly property bool active: workspaces.monitor?.activeWorkspace === modelData

            width: active ? 40 : 24
            height: workspaces.height

            Behavior on width {
                NumberAnimation { duration: 200; easing.type: Easing.OutCubic }
            }

            Rectangle {
                anchors.centerIn: parent
                width: entry.active ? 28 : 5
                height: entry.active ? 8 : 5
                radius: height / 2
                color: entry.active ? Theme.accent
                    : entry.modelData.urgent ? Theme.error : Theme.textMuted
                opacity: entry.active ? 0.9 : mouse.containsMouse ? 0.6 : 1

                Behavior on width {
                    NumberAnimation { duration: 200; easing.type: Easing.OutCubic }
                }
                Behavior on height {
                    NumberAnimation { duration: 200; easing.type: Easing.OutCubic }
                }
            }

            MouseArea {
                id: mouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                // Hyprland uses a Lua config, so dispatchers are Lua as well.
                onClicked: Hyprland.dispatch(`hl.dsp.focus({ workspace = "${entry.modelData.id}" })`)
            }
        }
    }
}

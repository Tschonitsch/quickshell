// Workspaces.qml
// Workspaces of one monitor: a dot each, a pill for the active one. Opens a
// panel while the mouse is over them.

import QtQuick
import Quickshell
import Quickshell.Hyprland
import qs

Row {
    id: workspaces
    required property ShellScreen screen
    property Component details: null    // content of the panel
    property var popouts: null          // BarPopout that shows it
    readonly property var monitor: Hyprland.monitorFor(screen)

    HoverHandler {
        onHoveredChanged: {
            if (!workspaces.details || !workspaces.popouts)
                return;
            if (hovered)
                workspaces.popouts.enter(workspaces, workspaces.details);
            else
                workspaces.popouts.leave(workspaces);
        }
    }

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
                opacity: entry.active ? 0.9 : 1

                Behavior on width {
                    NumberAnimation { duration: 200; easing.type: Easing.OutCubic }
                }
                Behavior on height {
                    NumberAnimation { duration: 200; easing.type: Easing.OutCubic }
                }
            }
        }
    }
}

// Workspaces.qml
// Workspaces of one monitor. A short line marks the active one and glides to the
// next. The others are dots: large with windows, small when empty, pulsing when
// one needs attention. Each has a fixed place, so nothing else moves.

import QtQuick
import Quickshell
import Quickshell.Hyprland
import qs

Item {
    id: workspaces
    required property ShellScreen screen

    // ---------- State ----------
    readonly property var monitor: Hyprland.monitorFor(screen)
    property var entries: Hyprland.workspaces.values
        .filter(workspace => workspace.id > 0 && workspace.monitor === monitor)
        .sort((a, b) => a.id - b.id)
    property var activeEntry: monitor?.activeWorkspace ?? null
    property bool focused: Hyprland.focusedMonitor === monitor
    readonly property int activeIndex: Math.max(0, entries.indexOf(activeEntry))

    // ---------- Sizes ----------
    readonly property int slotWidth: 26
    readonly property int lineLength: 22
    readonly property int lineHeight: 10

    implicitWidth: entries.length * slotWidth
    width: implicitWidth

    // No animation while the bar is being built.
    property bool ready: false
    Component.onCompleted: Qt.callLater(() => ready = true)

    // ---------- Dots ----------
    Repeater {
        model: ScriptModel {
            values: workspaces.entries
        }

        Item {
            id: entry
            required property var modelData
            readonly property int position: workspaces.entries.indexOf(modelData)
            readonly property bool active: position === workspaces.activeIndex
            readonly property bool occupied: modelData.toplevels.values.length > 0

            x: position * workspaces.slotWidth
            width: workspaces.slotWidth
            height: workspaces.height

            Rectangle {
                id: dot
                anchors.centerIn: parent
                width: entry.occupied || entry.modelData.urgent ? 10 : 6
                height: width
                radius: Theme.corner(width / 2)
                color: entry.modelData.urgent ? Theme.error
                    : entry.occupied ? Theme.accent : Theme.textMuted
                opacity: entry.active ? 0 : entry.occupied || entry.modelData.urgent ? 0.75 : 0.6

                Behavior on width {
                    NumberAnimation { duration: 220; easing.type: Easing.OutBack }
                }
                Behavior on opacity {
                    NumberAnimation { duration: 180 }
                }

                SequentialAnimation on scale {
                    running: entry.modelData.urgent && !entry.active
                    loops: Animation.Infinite
                    onStopped: dot.scale = 1
                    NumberAnimation { to: 1.4; duration: 450; easing.type: Easing.InOutSine }
                    NumberAnimation { to: 1; duration: 450; easing.type: Easing.InOutSine }
                }
            }
        }
    }

    // ---------- Active Workspace ----------
    Rectangle {
        id: line
        visible: workspaces.entries.length > 0
        x: workspaces.activeIndex * workspaces.slotWidth + (workspaces.slotWidth - width) / 2
        width: workspaces.lineLength
        height: workspaces.lineHeight
        radius: Theme.corner(height / 2)
        anchors.verticalCenter: parent.verticalCenter
        color: Theme.accent
        opacity: workspaces.focused ? 1 : 0.6       // the monitor in use is brighter

        Behavior on x {
            enabled: workspaces.ready
            NumberAnimation { duration: 180; easing.type: Easing.OutCubic }
        }
        Behavior on opacity {
            NumberAnimation { duration: 200 }
        }
    }
}

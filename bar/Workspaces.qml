// Workspaces.qml
// Workspaces of one monitor. A line marks the active one and glides to the next
// like a drop; it is longer the more windows are open there. The others are
// dots: large with windows, small when empty, pulsing when one needs attention.
// Opens a panel while the mouse is over them.

import QtQuick
import Quickshell
import Quickshell.Hyprland
import qs

Item {
    id: workspaces
    required property ShellScreen screen
    property Component details: null    // content of the panel
    property var popouts: null          // BarPopout that shows it

    // ---------- State ----------
    readonly property var monitor: Hyprland.monitorFor(screen)
    property var entries: Hyprland.workspaces.values
        .filter(workspace => workspace.id > 0 && workspace.monitor === monitor)
        .sort((a, b) => a.id - b.id)
    property var activeEntry: monitor?.activeWorkspace ?? null
    property bool focused: Hyprland.focusedMonitor === monitor
    readonly property int activeIndex: Math.max(0, entries.indexOf(activeEntry))
    readonly property int activeWindows: activeEntry?.toplevels.values.length ?? 0

    // ---------- Sizes ----------
    readonly property int slotWidth: 22         // room of a dot
    readonly property int lineHeight: 10
    property real lineLength: 26 + 8 * Math.min(activeWindows, 4)
    readonly property int gap: 12               // dot room around the line

    implicitWidth: Math.max(0, entries.length - 1) * slotWidth + lineLength + gap
    width: implicitWidth

    // No animation while the bar is being built.
    property bool ready: false
    Component.onCompleted: Qt.callLater(() => ready = true)

    Behavior on lineLength {
        enabled: workspaces.ready
        NumberAnimation { duration: 260; easing.type: Easing.OutCubic }
    }

    // ---------- Panel ----------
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
            // Dots behind the line move aside for it.
            property real shift: position > workspaces.activeIndex ? 1 : 0

            x: position * workspaces.slotWidth
                + shift * (workspaces.lineLength + workspaces.gap - workspaces.slotWidth)
            width: workspaces.slotWidth
            height: workspaces.height

            Behavior on shift {
                enabled: workspaces.ready
                NumberAnimation { duration: 260; easing.type: Easing.OutCubic }
            }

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
    // One end runs ahead and the other follows, so the line stretches.
    Rectangle {
        id: line
        property real head: workspaces.activeIndex * workspaces.slotWidth
        property real tail: workspaces.activeIndex * workspaces.slotWidth

        visible: workspaces.entries.length > 0
        x: Math.min(head, tail) + workspaces.gap / 2
        width: Math.abs(head - tail) + workspaces.lineLength
        height: workspaces.lineHeight
        radius: Theme.corner(height / 2)
        anchors.verticalCenter: parent.verticalCenter
        color: Theme.accent
        opacity: workspaces.focused ? 1 : 0.6       // the monitor in use is brighter

        Behavior on head {
            enabled: workspaces.ready
            NumberAnimation { duration: 160; easing.type: Easing.OutCubic }
        }
        Behavior on tail {
            enabled: workspaces.ready
            NumberAnimation { duration: 420; easing.type: Easing.OutCubic }
        }
        Behavior on opacity {
            NumberAnimation { duration: 200 }
        }
    }
}

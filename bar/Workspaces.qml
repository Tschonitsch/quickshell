// Workspaces.qml
// Workspaces of one monitor. A short line marks the active one and glides to the
// next. The others are dots: large with windows, small when empty, pulsing when
// one needs attention. Each has a fixed place, so nothing else moves. The mouse
// over one opens a small picture of it, a click on either goes there.

// ---------- Imports ----------
import QtQuick
import Quickshell
import Quickshell.Hyprland
import qs
import qs.bar.popouts
// ---------- Imports ----------

Item {
    // ---------- Properties ----------
    id: workspaces
    required property ShellScreen screen
    property var popouts: null          // BarPopout that shows the picture
    property var hoveredEntry: null     // stays set while the panel closes
    // ---------- Properties ----------

    // ---------- State ----------
    readonly property var monitor: Hyprland.monitorFor(screen)
    property var entries: Hyprland.workspaces.values
        .filter(workspace => workspace.id > 0 && workspace.monitor === monitor)
        .sort((a, b) => a.id - b.id)
    property var activeEntry: monitor?.activeWorkspace ?? null
    property bool focused: Hyprland.focusedMonitor === monitor
    readonly property int activeIndex: Math.max(0, entries.indexOf(activeEntry))
    // ---------- State ----------

    // ---------- Sizes ----------
    readonly property int slotWidth: 26
    readonly property int lineLength: 22
    readonly property int lineHeight: 10

    implicitWidth: entries.length * slotWidth
    width: implicitWidth

    // No animation while the bar is being built.
    property bool ready: false
    Component.onCompleted: Qt.callLater(() => ready = true)

    function go(workspace) {
        if (!workspace)
            return;
        popouts?.close();
        Hyprland.dispatch("hl.dsp.focus({ workspace = " + workspace.id + " })");
    }

    // The same for all, so moving on only swaps the workspace in it.
    Component {
        id: preview

        WorkspacePopout {
            workspace: workspaces.hoveredEntry
            screen: workspaces.screen
            onClicked: workspaces.go(workspace)
        }
    }
    // ---------- Sizes ----------

    // ---------- Dots ----------
    Repeater {
        // ---------- Entry ----------
        model: ScriptModel {
            values: workspaces.entries
        }
        // ---------- Entry ----------

        // ---------- Entry ----------
        Item {
            // ---------- Properties ----------
            id: entry
            required property var modelData
            readonly property Component details: preview
            readonly property int position: workspaces.entries.indexOf(modelData)
            readonly property bool active: position === workspaces.activeIndex
            readonly property bool lit: hover.hovered
            readonly property bool occupied: modelData.toplevels.values.length > 0

            x: position * workspaces.slotWidth
            width: workspaces.slotWidth
            height: workspaces.height
            // ---------- Properties ----------

            // ---------- Hover ----------
            HoverHandler {
                id: hover
                cursorShape: Qt.PointingHandCursor
                onHoveredChanged: {
                    if (hovered) {
                        workspaces.hoveredEntry = entry.modelData;
                        workspaces.popouts?.enter(entry, preview);
                    } else {
                        workspaces.popouts?.leave(entry);
                    }
                }
            }
            // ---------- Hover ----------

            // ---------- Tap Handler ----------
            TapHandler {
                onTapped: workspaces.go(entry.modelData)
            }
            // ---------- Tap Handler ----------

            // ---------- Hover Spot ----------
            // Soft spot behind the one under the mouse
            Rectangle {
                anchors.centerIn: parent
                width: 26
                height: 26
                radius: Theme.corner(13)
                color: Theme.accent
                opacity: entry.lit ? 0.22 : 0
                scale: entry.lit ? 1 : 0.4

                Behavior on opacity {
                    NumberAnimation { duration: 160 }
                }
                Behavior on scale {
                    NumberAnimation { duration: 220; easing.type: Easing.OutBack }
                }
            }
            // ---------- Hover Spot ----------

            // ---------- Dot ----------
            Rectangle {
                id: dot
                anchors.centerIn: parent
                width: (entry.occupied || entry.modelData.urgent ? 10 : 6) + (entry.lit ? 3 : 0)
                height: width
                radius: Theme.corner(width / 2)
                color: entry.modelData.urgent ? Theme.error
                    : entry.occupied ? Theme.accent : Theme.textMuted
                opacity: entry.active ? 0 : entry.lit ? 1 : entry.occupied || entry.modelData.urgent ? 0.75 : 0.6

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
            // ---------- Dot ----------
        }
        // ---------- Entry ----------
    }
    // ---------- Dots ----------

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
    // ---------- Active Workspace ----------
}

// ChatWindow.qml
// AI menu at the left screen edge. Opens where the mouse rests at that
// edge, or on the focused monitor. It grows out of the frame and stays open
// until Escape or a click next to it.
//
//   qs ipc call ai toggle | open | close

import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Wayland
import qs
import qs.ai
import qs.frame

Scope {
    id: root

    // ---------- Options ----------
    readonly property int panelWidth: 560
    readonly property int verticalMargin: 100   // free space above and below
    // Hover strip at the left edge: the frame and the gap next to it, so it
    // covers no window. Wider than the frame, because the mouse does not stop
    // here when another monitor is on the left.
    readonly property int triggerWidth: Theme.frameWidth + 10
    readonly property int triggerHeight: 900
    readonly property int openDelay: 200

    // ---------- State ----------
    property string screenName              // monitor with the open menu, or empty

    function open() {
        screenName = Hyprland.focusedMonitor?.name ?? Quickshell.screens[0].name;
    }

    function close() {
        screenName = "";
        hoverPause.restart();
    }

    // Otherwise it would reopen while the mouse is still at the edge.
    Timer {
        id: hoverPause
        interval: 500
    }

    // ---------- Window per Monitor ----------
    // Always there, but only the hover strip accepts the mouse while closed.
    Variants {
        model: Quickshell.screens

        PanelWindow {
            id: window
            required property var modelData
            readonly property bool active: root.screenName === modelData.name
            screen: modelData

            // Anchored to the left only, which centers it vertically.
            anchors.left: true
            implicitWidth: surface.implicitWidth
            implicitHeight: surface.implicitHeight
            color: "transparent"
            exclusionMode: ExclusionMode.Ignore
            WlrLayershell.namespace: "quickshell-ai"
            WlrLayershell.keyboardFocus: active
                ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

            mask: Region {
                item: hoverArea
            }

            // ---------- Hover ----------
            Item {
                id: hoverArea
                anchors.verticalCenter: parent.verticalCenter
                width: window.active ? parent.width : root.triggerWidth
                height: window.active ? parent.height : Math.min(parent.height, root.triggerHeight)

                HoverHandler {
                    onHoveredChanged: {
                        if (hovered && !window.active && !hoverPause.running)
                            openTimer.restart();
                        else
                            openTimer.stop();
                    }
                }
            }

            Timer {
                id: openTimer
                interval: root.openDelay
                onTriggered: root.screenName = window.modelData.name
            }

            // ---------- Menu ----------
            FramePanel {
                id: surface
                anchors.fill: parent
                atLeft: true
                open: window.active
                contentWidth: root.panelWidth
                contentHeight: window.modelData.height - 2 * root.verticalMargin

                Loader {
                    anchors.fill: parent
                    active: window.active || surface.progress > 0
                    focus: true
                    sourceComponent: ChatPanel {
                        onCloseRequested: root.close()
                    }
                }
            }

            // ---------- Close on Outside Click ----------
            // Starts a moment later: taking over the keyboard moves the focus,
            // which would end the grab and close the menu right away.
            property bool grabReady: false
            onActiveChanged: {
                grabReady = false;
                if (active)
                    grabDelay.restart();
                else
                    grabDelay.stop();
            }

            Timer {
                id: grabDelay
                interval: 150
                onTriggered: window.grabReady = true
            }

            HyprlandFocusGrab {
                windows: [window]
                active: window.active && window.grabReady
                onCleared: {
                    if (window.active)
                        root.close();
                }
            }
        }
    }

    // ---------- IPC ----------
    IpcHandler {
        target: "ai"

        function toggle(): void {
            if (root.screenName !== "")
                root.close();
            else
                root.open();
        }

        function open(): void {
            root.open();
        }

        function close(): void {
            root.close();
        }
    }
}

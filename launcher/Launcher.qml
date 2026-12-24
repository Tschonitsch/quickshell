// Launcher.qml
// Window and control of the app launcher. Opens at the bottom of the focused
// monitor, or where the mouse touches the bottom edge. It grows out of the frame.
//
//   qs ipc call launcher toggle | open | close

import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Wayland
import qs
import qs.frame
import qs.launcher

Scope {
    id: root

    // Emitted when the gear is clicked.
    signal settingsRequested()

    // ---------- Options ----------
    readonly property int triggerWidth: 500    // hover strip at the bottom edge
    readonly property int triggerHeight: Theme.frameWidth
    readonly property int hoverOpenDelay: 200
    readonly property int hoverCloseDelay: 400

    // ---------- State ----------
    property bool closing: false
    property bool openedByHover: false
    readonly property bool active: window.visible && !closing

    // ---------- Open and Close ----------
    function openOn(screen, byHover) {
        leaveTimer.stop();
        root.closing = false;
        root.openedByHover = byHover;
        if (screen)
            window.screen = screen;
        window.visible = true;
        surface.open = true;
        content.reset();
    }

    function open() {
        const focused = Hyprland.focusedMonitor;
        const match = focused
            ? Quickshell.screens.find(screen => screen.name === focused.name) : null;
        root.openOn(match ?? null, false);
    }

    function close() {
        if (!root.active)
            return;
        leaveTimer.stop();
        root.closing = true;
        surface.open = false;
    }

    // ---------- Window ----------
    // Touches the screen edge, so the panel can grow out of the frame.
    PanelWindow {
        id: window
        visible: false
        anchors.bottom: true
        implicitWidth: surface.implicitWidth
        implicitHeight: surface.implicitHeight
        color: "transparent"
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.namespace: "quickshell-launcher"
        WlrLayershell.layer: WlrLayer.Overlay
        // Release the keyboard as soon as closing starts.
        WlrLayershell.keyboardFocus: root.closing
            ? WlrKeyboardFocus.None : WlrKeyboardFocus.Exclusive

        FramePanel {
            id: surface
            anchors.fill: parent
            atBottom: true
            contentWidth: content.implicitWidth
            contentHeight: content.implicitHeight
            onClosed: {
                window.visible = false;
                root.closing = false;
                hoverPause.restart();
            }

            LauncherPanel {
                id: content
                anchors.fill: parent
                color: "transparent"        // drawn by the frame panel
                onCloseRequested: root.close()
                onSettingsRequested: {
                    root.close();
                    root.settingsRequested();
                }
            }
        }

        // ---------- Close on Leave ----------
        // Only if opened by hover and nothing has been typed yet.
        Item {
            anchors.fill: parent

            HoverHandler {
                onHoveredChanged: {
                    if (hovered)
                        leaveTimer.stop();
                    else if (root.active && root.openedByHover)
                        leaveTimer.restart();
                }
            }
        }
    }

    Timer {
        id: leaveTimer
        interval: root.hoverCloseDelay
        onTriggered: {
            if (content.query === "")
                root.close();
        }
    }

    // ---------- Hover Strip per Monitor ----------
    // Short pause after closing, otherwise the launcher would reopen right away
    // while the mouse is still at the bottom edge.
    Timer {
        id: hoverPause
        interval: 400
    }

    Variants {
        model: Quickshell.screens

        PanelWindow {
            id: trigger
            required property var modelData
            screen: modelData
            anchors.bottom: true
            implicitWidth: root.triggerWidth
            implicitHeight: root.triggerHeight
            color: "transparent"
            exclusionMode: ExclusionMode.Ignore
            WlrLayershell.namespace: "quickshell-launcher-trigger"

            Item {
                anchors.fill: parent

                HoverHandler {
                    onHoveredChanged: {
                        if (hovered && !hoverPause.running && !window.visible)
                            openTimer.restart();
                        else
                            openTimer.stop();
                    }
                }
            }

            Timer {
                id: openTimer
                interval: root.hoverOpenDelay
                onTriggered: root.openOn(trigger.modelData, true)
            }
        }
    }

    // ---------- Close on Outside Click ----------
    HyprlandFocusGrab {
        windows: [window]
        active: root.active
        onCleared: root.close()
    }

    // ---------- IPC ----------
    IpcHandler {
        target: "launcher"

        function toggle(): void {
            if (root.active)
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

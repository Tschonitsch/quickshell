// NotificationCenterPopup.qml
// Window of the notification center in the top right corner. Closes with Esc
// or an outside click and slides out to the right. Also opens when the mouse
// rests at the right edge below Waybar, and then closes when the mouse leaves.

import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import qs
import qs.config
import qs.frame
import qs.notifications

Scope {
    id: root

    // ---------- Options ----------
    readonly property int topMargin: 57         // below the bar and its curve
    readonly property int triggerWidth: Theme.frameWidth       // hover strip at the right edge
    readonly property int triggerHeight: 300
    readonly property int hoverOpenDelay: 200
    readonly property int hoverCloseDelay: 400

    // ---------- State ----------
    property bool closing: false
    property bool openedByHover: false
    readonly property bool active: window.visible && !closing
    readonly property string screenName: window.screen ? window.screen.name : ""

    // ---------- Open and Close ----------
    // Without a name: on the focused monitor.
    function open(screenName, byHover = false) {
        const wanted = screenName || Hyprland.focusedMonitor?.name;
        const match = Quickshell.screens.find(screen => screen.name === wanted);
        leaveTimer.stop();
        root.closing = false;
        root.openedByHover = byHover;
        if (match)
            window.screen = match;
        window.visible = true;
        surface.open = true;
        NotificationService.hideAllPopups();
    }

    function close() {
        if (!root.active)
            return;
        leaveTimer.stop();
        root.closing = true;
        surface.open = false;
    }

    function toggle(screenName) {
        if (root.active)
            root.close();
        else
            root.open(screenName);
    }

    // ---------- Window ----------
    PanelWindow {
        id: window
        visible: false
        anchors {
            top: true
            right: true
        }
        margins.top: root.topMargin
        implicitWidth: surface.implicitWidth
        implicitHeight: surface.implicitHeight
        color: "transparent"
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.namespace: "quickshell-notification-center"
        WlrLayershell.layer: WlrLayer.Overlay
        // Opened by hover it must not take the keyboard away from other windows.
        WlrLayershell.keyboardFocus: root.closing || root.openedByHover
            ? WlrKeyboardFocus.None : WlrKeyboardFocus.Exclusive

        FramePanel {
            id: surface
            anchors.fill: parent
            contentWidth: view.implicitWidth
            contentHeight: view.implicitHeight
            onClosed: {
                window.visible = false;
                root.closing = false;
                hoverPause.restart();
            }

            NotificationCenterView {
                id: view
                anchors.fill: parent
                color: "transparent"        // drawn by the frame panel
                notifs: [...NotificationService.notifications].reverse()
                dnd: Config.notifications.doNotDisturb
                timeTextFor: id => NotificationService.relativeTime(id)
                onDndToggled: NotificationService.toggleDnd()
                onClearRequested: NotificationService.clearAll()
            }
        }

        Shortcut {
            sequence: "Escape"
            onActivated: root.close()
        }

        // ---------- Close on Leave ----------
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
        onTriggered: root.close()
    }

    // ---------- Fullscreen Check ----------
    // hasFullscreen is also true for maximized windows, so additionally check
    // that a window on this screen is really fullscreen.
    function fullscreenOn(screen) {
        const monitor = Hyprland.monitorFor(screen);
        return !!monitor?.activeWorkspace?.hasFullscreen
            && ToplevelManager.toplevels.values.some(toplevel =>
                toplevel.fullscreen && toplevel.screens.includes(screen));
    }

    // ---------- Hover Strip per Monitor ----------
    // Short pause after closing, otherwise the center would reopen right away
    // while the mouse is still at the edge.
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
            visible: !root.fullscreenOn(modelData)
            anchors {
                top: true
                right: true
            }
            margins.top: root.topMargin
            implicitWidth: root.triggerWidth
            implicitHeight: root.triggerHeight
            color: "transparent"
            exclusionMode: ExclusionMode.Ignore
            WlrLayershell.namespace: "quickshell-notification-trigger"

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
                onTriggered: {
                    if (!root.fullscreenOn(trigger.modelData))
                        root.open(trigger.modelData.name, true);
                }
            }
        }
    }

    // ---------- Requests from Other Components ----------
    Connections {
        target: NotificationService
        function onCenterRequested() {
            root.open("");
        }
    }

    // ---------- Close on Outside Click ----------
    HyprlandFocusGrab {
        windows: [window]
        active: root.active && !root.openedByHover
        onCleared: root.close()
    }
}

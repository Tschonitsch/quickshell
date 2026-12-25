// EdgeMenu.qml
// Menu that grows out of the frame at one screen edge. Its window and content
// only exist while it is open: every window costs several MB of memory, even
// if nothing is visible in it.
//
// "content" is a Component. Its implicitWidth and implicitHeight are the size.

import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import qs.frame

Scope {
    id: menu

    // ---------- Options ----------
    required property string name               // part of the layer namespace
    property string edge: "right"               // or "left" or "bottom"
    property int topMargin: -1                  // distance from the top, -1 for centered
    property int layer: WlrLayer.Overlay
    // Takes the keyboard and closes on Escape or a click next to it
    property bool keyboard: true
    property bool closeOnLeave: false           // when the mouse leaves
    property int leaveDelay: 400
    // Otherwise it would reopen while the mouse is still at the edge.
    property int reopenPause: 400
    property Component content

    // ---------- State ----------
    property var targetScreen: null
    property bool closing: false
    property bool openedByHover: false
    readonly property bool active: loader.active && !closing
    readonly property string screenName: targetScreen?.name ?? ""
    readonly property var item: loader.item?.page ?? null

    // ---------- Open and Close ----------
    // Without a name: on the focused monitor.
    function open(screenName = "", byHover = false) {
        if (byHover && (active || pause.running))
            return;
        const wanted = screenName || Hyprland.focusedMonitor?.name;
        const screen = Quickshell.screens.find(entry => entry.name === wanted) ?? Quickshell.screens[0];
        // Open on another monitor: start over there.
        if (loader.active && screen !== targetScreen)
            loader.active = false;
        openedByHover = byHover;
        targetScreen = screen;
        closing = false;
        loader.active = true;
    }

    function close() {
        if (!active)
            return;
        closing = true;
        // Closed before it became visible, so there is nothing to slide back.
        if (!loader.item?.shown)
            unload();
    }

    function toggle(screenName = "") {
        if (active)
            close();
        else
            open(screenName);
    }

    // Deferred, so the window is not destroyed inside its own signal.
    function unload() {
        Qt.callLater(() => {
            if (!closing)
                return;
            loader.active = false;
            closing = false;
            pause.restart();
        });
    }

    Timer {
        id: pause
        interval: menu.reopenPause
    }

    // ---------- Window ----------
    LazyLoader {
        id: loader

        PanelWindow {
            id: window
            readonly property alias page: pageLoader.item
            property bool shown: false

            screen: menu.targetScreen
            // Anchored to one edge only, which centers it there.
            anchors {
                top: menu.topMargin >= 0
                right: menu.edge === "right"
                left: menu.edge === "left"
                bottom: menu.edge === "bottom"
            }
            margins.top: Math.max(0, menu.topMargin)
            implicitWidth: surface.implicitWidth
            implicitHeight: surface.implicitHeight
            color: "transparent"
            exclusionMode: ExclusionMode.Ignore
            WlrLayershell.namespace: "quickshell-" + menu.name
            WlrLayershell.layer: menu.layer
            // Released as soon as closing starts
            WlrLayershell.keyboardFocus: menu.keyboard && !menu.closing
                ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

            Component.onCompleted: {
                Qt.callLater(() => shown = true);
                hover.check();
            }

            FramePanel {
                id: surface
                anchors.fill: parent
                atLeft: menu.edge === "left"
                atBottom: menu.edge === "bottom"
                open: window.shown && !menu.closing
                contentWidth: pageLoader.implicitWidth
                contentHeight: pageLoader.implicitHeight
                onClosed: menu.unload()

                Loader {
                    id: pageLoader
                    anchors.fill: parent
                    focus: true
                    sourceComponent: menu.content
                }
            }

            Shortcut {
                enabled: menu.keyboard
                sequence: "Escape"
                onActivated: menu.close()
            }

            // ---------- Close on Leave ----------
            Item {
                anchors.fill: parent

                HoverHandler {
                    id: hover
                    readonly property bool leaving: menu.closeOnLeave && !hovered

                    function check() {
                        if (leaving)
                            leaveTimer.restart();
                        else
                            leaveTimer.stop();
                    }
                    onLeavingChanged: check()
                }
            }

            Timer {
                id: leaveTimer
                interval: menu.leaveDelay
                onTriggered: menu.close()
            }

            // ---------- Close on Outside Click ----------
            // Starts a moment later: taking over the keyboard moves the focus,
            // which would end the grab and close the menu right away.
            // Also when it is opened again while it is closing.
            Timer {
                id: grabDelay
                property bool done: false
                readonly property bool wanted: menu.keyboard && menu.active
                interval: 150
                running: wanted
                onWantedChanged: done = false
                onTriggered: done = true
            }

            HyprlandFocusGrab {
                windows: [window]
                active: grabDelay.done && grabDelay.wanted
                onCleared: menu.close()
            }
        }
    }
}

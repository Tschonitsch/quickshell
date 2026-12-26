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

    // ---------- Close on Outside Click ----------
    // A transparent window over every monitor, with a hole where the menu is.
    // A focus grab of Hyprland would do the same, but with it the mouse gets
    // lost in the menu and nothing lights up under it.
    Variants {
        model: menu.active && menu.keyboard ? Quickshell.screens : []

        PanelWindow {
            id: outside
            required property var modelData
            readonly property var page: loader.item
            readonly property bool here: modelData === menu.targetScreen && !!page

            screen: modelData
            anchors {
                top: true
                bottom: true
                left: true
                right: true
            }
            color: "transparent"
            exclusionMode: ExclusionMode.Ignore
            WlrLayershell.namespace: "quickshell-" + menu.name + "-outside"
            WlrLayershell.layer: menu.layer

            mask: Region {
                width: outside.width
                height: outside.height

                Region {
                    readonly property real across: outside.here ? outside.page.implicitWidth : 0
                    readonly property real down: outside.here ? outside.page.implicitHeight : 0
                    intersection: Intersection.Subtract
                    x: menu.edge === "left" ? 0 : menu.edge === "right" ? outside.width - across
                        : (outside.width - across) / 2
                    y: menu.edge === "bottom" ? outside.height - down
                        : menu.topMargin >= 0 ? menu.topMargin : (outside.height - down) / 2
                    width: across
                    height: down
                }
            }

            MouseArea {
                anchors.fill: parent
                acceptedButtons: Qt.AllButtons
                onPressed: menu.close()
            }
        }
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

                // ---------- Close on Leave ----------
                // Inside the panel: an item on top of it would keep the mouse
                // from the buttons, which then do not light up.
                HoverHandler {
                    id: hover
                    parent: surface      // the whole panel, up to the screen edge
                    readonly property bool leaving: menu.closeOnLeave && !hovered

                    function check() {
                        if (leaving)
                            leaveTimer.restart();
                        else
                            leaveTimer.stop();
                    }
                    onLeavingChanged: check()
                }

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

            Timer {
                id: leaveTimer
                interval: menu.leaveDelay
                onTriggered: menu.close()
            }
        }
    }
}

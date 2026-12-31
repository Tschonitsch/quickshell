// EdgeMenu.qml
// Menu that grows out of the frame at one screen edge. Its window and content
// only exist while it is open: every window costs several MB of memory, even
// if nothing is visible in it.
//
// "content" is a Component. Its implicitWidth and implicitHeight are the size.

// ---------- Imports ----------
import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import qs
import qs.config
import qs.frame
// ---------- Imports ----------

Scope {
    // ---------- Properties ----------
    id: menu
    // ---------- Properties ----------

    // ---------- Options ----------
    required property string name               // part of the layer namespace
    property string edge: "right"               // or "left" or "bottom"
    // Side menus: from below the bar to the frame at the bottom
    property bool belowBar: false
    property int layer: WlrLayer.Overlay
    // Takes the keyboard and closes on Escape or a click next to it
    property bool keyboard: true
    // Without that, it still takes the keyboard while the mouse is over it.
    property bool keysOnHover: false
    property bool closeOnLeave: false           // when the mouse leaves
    property int leaveDelay: 400
    // Otherwise it would reopen while the mouse is still at the edge.
    property int reopenPause: 400
    property Component content
    // ---------- Options ----------

    // ---------- Place Below the Bar ----------
    // The gap leaves room for the curves of the frame and of the menu itself.
    readonly property int gap: 40
    property real upper: (Config.bar.enabled ? 42 : Theme.frameWidth) + gap
    readonly property real panelHeight:
        (targetScreen?.height ?? 1080) - upper - gap - Theme.frameWidth
    // Distance of the menu from the top, its own curve included. -1 for centered.
    readonly property real topMargin: belowBar ? upper - Theme.frameRadius : -1
    // Where it is without the bar. The window always reaches up to here, so only
    // the menu inside of it moves. A window that changes its size stutters.
    readonly property int highest: Theme.frameWidth + gap - Theme.frameRadius

    // Moves together with the bar.
    Behavior on upper {
        NumberAnimation { duration: 220; easing.type: Easing.InOutCubic }
    }
    // ---------- Place Below the Bar ----------

    // ---------- State ----------
    property var targetScreen: null
    property bool closing: false
    property bool openedByHover: false
    readonly property bool active: loader.active && !closing
    readonly property string screenName: targetScreen?.name ?? ""
    readonly property var item: loader.item?.page ?? null
    // ---------- State ----------

    // ---------- Open and Close ----------
    // Without a name: on the focused monitor.
    function open(screenName = "", byHover = false) {
        if (byHover && (active || pause.running))
            return;
        const screen = Screens.pick(screenName);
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
    // ---------- Open and Close ----------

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
                    readonly property real across: outside.here ? outside.page.surface.width : 0
                    readonly property real down: outside.here ? outside.page.surface.height : 0
                    intersection: Intersection.Subtract
                    x: menu.edge === "left" ? 0 : menu.edge === "right" ? outside.width - across
                        : (outside.width - across) / 2
                    y: menu.edge === "bottom" ? outside.height - down
                        : menu.belowBar ? menu.topMargin : (outside.height - down) / 2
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
    // ---------- Close on Outside Click ----------

    // ---------- Window ----------
    LazyLoader {
        // ---------- Properties ----------
        id: loader
        // ---------- Properties ----------

        // ---------- Window ----------
        PanelWindow {
            // ---------- Properties ----------
            id: window
            readonly property alias page: pageLoader.item
            readonly property alias surface: surface
            property bool shown: false

            screen: menu.targetScreen
            // Anchored to one edge only, which centers it there.
            anchors {
                top: menu.belowBar
                right: menu.edge === "right"
                left: menu.edge === "left"
                bottom: menu.edge === "bottom"
            }
            margins.top: menu.belowBar ? menu.highest : 0
            implicitWidth: surface.implicitWidth
            implicitHeight: menu.belowBar
                ? Math.round(menu.topMargin - menu.highest + surface.implicitHeight)
                : surface.implicitHeight
            // The room above the menu lets clicks through to the bar.
            mask: Region { item: surface }
            color: "transparent"
            exclusionMode: ExclusionMode.Ignore
            WlrLayershell.namespace: "quickshell-" + menu.name
            WlrLayershell.layer: menu.layer
            // Released as soon as closing starts
            WlrLayershell.keyboardFocus: !menu.closing
                && (menu.keyboard || (menu.keysOnHover && hover.hovered))
                ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
            // ---------- Properties ----------

            // ---------- On Completed ----------
            Component.onCompleted: {
                Qt.callLater(() => shown = true);
                hover.check();
            }
            // ---------- On Completed ----------

            // ---------- Surface ----------
            FramePanel {
                id: surface
                anchors {
                    left: parent.left
                    right: parent.right
                    bottom: parent.bottom
                }
                height: menu.belowBar ? implicitHeight : parent.height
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
                // ---------- Close on Leave ----------
            }
            // ---------- Surface ----------

            // ---------- Shortcut ----------
            Shortcut {
                enabled: menu.keyboard || menu.keysOnHover
                sequence: "Escape"
                onActivated: menu.close()
            }
            // ---------- Shortcut ----------

            // ---------- Leave Timer ----------
            Timer {
                id: leaveTimer
                interval: menu.leaveDelay
                onTriggered: menu.close()
            }
            // ---------- Leave Timer ----------
        }
        // ---------- Window ----------
    }
    // ---------- Window ----------
}

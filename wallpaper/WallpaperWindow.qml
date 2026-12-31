// WallpaperWindow.qml
// Wallpaper switcher in the middle of the focused monitor. It is a layer
// instead of a window, so it cannot be moved, resized or made fullscreen.
//
//   qs ipc call wallpaper toggle | open | close

// ---------- Imports ----------
import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Wayland
import qs.config
import qs.wallpaper
// ---------- Imports ----------

Scope {
    // ---------- Properties ----------
    id: root
    // ---------- Properties ----------

    // ---------- Options ----------
    readonly property size layerSize: Qt.size(1400, 560)
    // ---------- Options ----------

    // ---------- Open and Close ----------
    property var targetScreen: null

    function open() {
        targetScreen = Screens.pick();
        // Already open, maybe on another monitor: reopen it here.
        loader.active = false;
        loader.active = true;
    }

    // Deferred, so the layer is not destroyed inside its own signal.
    function close() {
        Qt.callLater(() => loader.active = false);
    }
    // ---------- Open and Close ----------

    // ---------- Layer ----------
    LazyLoader {
        id: loader

        // Without anchors, the layer is centered on the monitor.
        PanelWindow {
            id: layer
            screen: root.targetScreen
            implicitWidth: root.layerSize.width
            implicitHeight: root.layerSize.height
            // Only the bar and the pictures are visible.
            color: "transparent"
            exclusionMode: ExclusionMode.Ignore
            WlrLayershell.namespace: "quickshell-wallpaper"
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

            WallpaperView {
                anchors.fill: parent
                onCloseRequested: root.close()
            }

            // ---------- Close on Outside Click ----------
            // Starts a moment later: a menu that is still closing, e.g. the
            // launcher, moves the focus and would end the grab right away.
            Timer {
                id: grabDelay
                property bool done: false
                interval: 400
                running: true
                onTriggered: done = true
            }

            HyprlandFocusGrab {
                windows: [layer]
                active: grabDelay.done
                onCleared: root.close()
            }
            // ---------- Close on Outside Click ----------
        }
    }
    // ---------- Layer ----------

    // ---------- IPC ----------
    IpcHandler {
        target: "wallpaper"

        function toggle(): void {
            if (loader.active)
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
    // ---------- IPC ----------
}

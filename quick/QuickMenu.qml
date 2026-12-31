// QuickMenu.qml
// Side bar with the most used settings, over the whole height of the left screen
// edge. Opens where the mouse rests at that edge, or on the focused monitor. It
// stays open until Escape or a click next to it.
//
//   qs ipc call quick toggle | open | close

// ---------- Imports ----------
import QtQuick
import Quickshell.Io
import Quickshell.Wayland
import qs.brightness
import qs.frame
import qs.quick
// ---------- Imports ----------

EdgeMenu {
    // ---------- Properties ----------
    id: root
    signal settingsRequested()
    signal pageRequested(string page)     // title of a settings page
    signal wallpaperRequested()

    // Finds the monitors before the first opening, which takes a moment.
    readonly property var brightness: BrightnessService

    name: "quick"
    edge: "left"
    belowBar: true
    layer: WlrLayer.Top
    // ---------- Properties ----------

    // ---------- Content ----------
    content: Component {
        QuickPanel {
            implicitHeight: root.panelHeight
            screenName: root.screenName
            onCloseRequested: root.close()
            onSettingsRequested: {
                root.close();
                root.settingsRequested();
            }
            onPageRequested: page => {
                root.close();
                root.pageRequested(page);
            }
            onWallpaperRequested: {
                root.close();
                root.wallpaperRequested();
            }
        }
    }
    // ---------- Content ----------

    // ---------- IPC ----------
    IpcHandler {
        target: "quick"

        function toggle(): void {
            root.toggle();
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

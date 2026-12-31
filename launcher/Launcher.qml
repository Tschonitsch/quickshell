// Launcher.qml
// Control of the app launcher. Opens at the bottom of the focused monitor, or
// where the mouse touches the bottom edge. It grows out of the frame.
//
//   qs ipc call launcher toggle | open | close

// ---------- Imports ----------
import QtQuick
import Quickshell.Io
import qs.frame
import qs.launcher
// ---------- Imports ----------

EdgeMenu {
    // ---------- Properties ----------
    id: root

    // Emitted when the gear is clicked (empty page) or a settings page is chosen.
    signal settingsRequested(string page)
    signal wallpaperRequested()

    name: "launcher"
    edge: "bottom"
    // Only if opened by hover and nothing has been typed yet.
    closeOnLeave: openedByHover && (item?.query ?? "") === ""
    // ---------- Properties ----------

    // ---------- Content ----------
    content: Component {
        LauncherPanel {
            color: "transparent"        // drawn by the frame panel
            Component.onCompleted: reset()
            onCloseRequested: root.close()
            onSettingsRequested: page => {
                root.close();
                root.settingsRequested(page);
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
        target: "launcher"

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

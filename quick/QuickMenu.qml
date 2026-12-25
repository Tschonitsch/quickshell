// QuickMenu.qml
// Small menu with the most used settings at the left screen edge. Opens where
// the mouse rests at that edge, or on the focused monitor. It stays open until
// Escape or a click next to it.
//
//   qs ipc call quick toggle | open | close

import QtQuick
import Quickshell.Io
import Quickshell.Wayland
import qs.frame
import qs.quick

EdgeMenu {
    id: root
    signal settingsRequested()

    name: "quick"
    edge: "left"
    layer: WlrLayer.Top

    content: Component {
        QuickPanel {
            onSettingsRequested: {
                root.close();
                root.settingsRequested();
            }
        }
    }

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
}

// QuickMenu.qml
// Side bar with the most used settings, over the whole height of the left screen
// edge. Opens where the mouse rests at that edge, or on the focused monitor. It
// stays open until Escape or a click next to it.
//
//   qs ipc call quick toggle | open | close

import QtQuick
import Quickshell.Io
import Quickshell.Wayland
import qs
import qs.brightness
import qs.config
import qs.frame
import qs.quick

EdgeMenu {
    id: root
    signal settingsRequested()
    signal pageRequested(string page)     // title of a settings page
    signal wallpaperRequested()

    // ---------- Height ----------
    // From below the bar to the frame at the bottom. The gap leaves room for the
    // curves of the frame and of the menu itself.
    readonly property int gap: 40
    readonly property int upper: (Config.bar.enabled ? 42 : Theme.frameWidth) + gap
    readonly property int panelHeight:
        (targetScreen?.height ?? 1080) - upper - gap - Theme.frameWidth

    // Remembers copied texts from the start, not only once the menu was open.
    readonly property var clipboard: ClipboardStore
    // Finds the monitors before the first opening, which takes a moment.
    readonly property var brightness: BrightnessService

    name: "quick"
    edge: "left"
    topMargin: upper - Theme.frameRadius       // its own curve is part of the window
    layer: WlrLayer.Top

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

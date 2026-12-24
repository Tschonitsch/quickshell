// NotificationToasts.qml
// Popup stack in the top right corner of one monitor.

import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.config
import qs.notifications

PanelWindow {
    id: panel
    required property var modelData
    screen: modelData

    // ---------- Window ----------
    anchors {
        top: true
        right: true
    }
    margins.top: 44                     // below Waybar
    implicitWidth: 400
    implicitHeight: Math.min(800, modelData.height - 60)
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.namespace: "quickshell-notifications"

    // Only the cards accept clicks, the rest of the window lets them through.
    mask: Region {
        item: clickArea
    }

    Item {
        id: clickArea
        anchors {
            top: parent.top
            right: parent.right
        }
        width: stack.cards.length > 0 ? parent.width : 0
        height: stack.cards.length > 0 ? Math.min(stack.height, parent.height) : 0
    }

    // ---------- Stack ----------
    NotificationStack {
        id: stack
        width: parent.width
        popups: NotificationService.popupsOn(panel.modelData.name)
        defaultTimeout: Config.notifications.popupSeconds * 1000
        onExpired: notif => NotificationService.expirePopup(notif)
    }
}

// NotificationToasts.qml
// Popup stack in the top right corner of one monitor. It keeps the same distance
// to the bar, or to the frame while the bar is hidden, as to the right side.

// ---------- Imports ----------
import QtQuick
import Quickshell
import Quickshell.Wayland
import qs
import qs.config
import qs.notifications
// ---------- Imports ----------

PanelWindow {
    // ---------- Properties ----------
    id: panel
    required property var modelData
    screen: modelData
    readonly property bool empty: stack.cards.length === 0
    // ---------- Properties ----------

    // ---------- Distance to the Edges ----------
    readonly property int barHeight: 42         // same as in bar/Bar.qml
    readonly property int gap: 10
    property real topMargin: (Config.bar.enabled ? barHeight : Theme.frameWidth) + gap

    // Moves together with the bar.
    Behavior on topMargin {
        NumberAnimation { duration: 220; easing.type: Easing.InOutCubic }
    }
    // ---------- Distance to the Edges ----------

    // ---------- Window ----------
    anchors {
        top: true
        right: true
    }
    implicitWidth: 400
    implicitHeight: Math.min(860, modelData.height)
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
            topMargin: panel.topMargin
            right: parent.right
        }
        width: stack.cards.length > 0 ? parent.width : 0
        height: stack.cards.length > 0 ? Math.min(stack.height, parent.height - panel.topMargin) : 0
    }
    // ---------- Window ----------

    // ---------- Stack ----------
    NotificationStack {
        id: stack
        y: panel.topMargin
        width: parent.width
        popups: NotificationService.popupsOn(panel.modelData.name)
        defaultTimeout: Config.notifications.popupSeconds * 1000
        onExpired: notif => NotificationService.expirePopup(notif)
        onOpened: (notif, card) => card.savePicture(NotificationService.picturePath(notif),
            picture => NotificationService.openPopup(notif, picture))
    }
    // ---------- Stack ----------
}

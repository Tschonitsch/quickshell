// LockView.qml
// The lock screen of one monitor: a card over the blurred wallpaper. It grows
// out of a lock and shrinks back into it when the password was right.

// ---------- Imports ----------
import QtQuick
import QtQuick.Effects
import qs
import qs.lock
// ---------- Imports ----------

Rectangle {
    // ---------- Properties ----------
    id: view
    required property var auth
    required property var info
    required property bool leaving      // unlocked, only the animation is left

    property bool open: false
    readonly property bool grown: open && !leaving
    readonly property int duration: 380

    color: Theme.bg
    // ---------- Properties ----------
    // ---------- On Completed ----------
    Component.onCompleted: Qt.callLater(() => open = true)
    // ---------- On Completed ----------

    // ---------- Wallpaper ----------
    // Blurred anyway, so a small copy is enough.
    Image {
        id: picture
        anchors.fill: parent
        visible: false
        source: view.info.wallpaper
        sourceSize.width: 1280
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
    }

    MultiEffect {
        anchors.fill: parent
        source: picture
        autoPaddingEnabled: false
        blurEnabled: true
        blur: 1
        blurMax: 64
        opacity: picture.status === Image.Ready ? 0.65 : 0

        Behavior on opacity {
            NumberAnimation { duration: 250 }
        }
    }
    // ---------- Wallpaper ----------

    // ---------- Card ----------
    Rectangle {
        // ---------- Properties ----------
        id: card
        readonly property int fullWidth: 1240
        readonly property int fullHeight: 640

        anchors.centerIn: parent
        // The same card on every monitor, only its size follows.
        scale: Math.min(1.3, (view.width - 80) / fullWidth, view.height * 0.65 / fullHeight)
        width: view.grown ? fullWidth : 140
        height: view.grown ? fullHeight : 140
        radius: Theme.corner(view.grown ? 48 : 70)
        color: Theme.bg
        clip: true
        // ---------- Properties ----------

        // ---------- Width Animation ----------
        Behavior on width {
            NumberAnimation { duration: view.duration; easing.type: Easing.OutCubic }
        }
        // ---------- Width Animation ----------
        // ---------- Height Animation ----------
        Behavior on height {
            NumberAnimation { duration: view.duration; easing.type: Easing.OutCubic }
        }
        // ---------- Height Animation ----------
        // ---------- Radius Animation ----------
        Behavior on radius {
            NumberAnimation { duration: view.duration; easing.type: Easing.OutCubic }
        }
        // ---------- Radius Animation ----------

        // ---------- Lock ----------
        Text {
            anchors.centerIn: parent
            text: view.leaving ? "\uf09c" : "\uf023"
            color: Theme.accent
            font.family: Theme.fontIcon
            font.pixelSize: 56
            opacity: view.grown ? 0 : 1

            Behavior on opacity {
                NumberAnimation { duration: 180 }
            }
        }
        // ---------- Lock ----------

        // ---------- Content ----------
        // Transparent at first, but it takes the password from the beginning.
        Item {
            // ---------- Properties ----------
            id: content
            anchors.centerIn: parent
            width: card.fullWidth - 48
            height: card.fullHeight - 48
            opacity: view.grown ? 1 : 0
            scale: view.grown ? 1 : 0.9

            readonly property int gap: 14
            readonly property int side: 330
            // ---------- Properties ----------

            // ---------- Content Fade ----------
            Behavior on opacity {
                NumberAnimation { duration: view.leaving ? 120 : view.duration }
            }
            // ---------- Content Fade ----------
            // ---------- Weather ----------
            Behavior on scale {
                NumberAnimation { duration: view.duration; easing.type: Easing.OutCubic }
            }
            // ---------- Weather ----------

            // ---------- Weather ----------
            LockWeather {
                id: weather
                width: content.side
                height: implicitHeight
            }
            // ---------- Weather ----------

            // ---------- Lock Media ----------
            LockMedia {
                anchors {
                    top: weather.bottom
                    topMargin: content.gap
                    bottom: parent.bottom
                }
                width: content.side
                player: view.info.player
            }
            // ---------- Lock Media ----------

            // ---------- Lock Login ----------
            LockLogin {
                anchors {
                    top: parent.top
                    bottom: parent.bottom
                    horizontalCenter: parent.horizontalCenter
                }
                width: parent.width - 2 * content.side - 60
                auth: view.auth
                face: view.info.face
            }
            // ---------- Lock Login ----------

            // ---------- Load ----------
            LockLoad {
                id: load
                anchors.right: parent.right
                width: content.side
                height: implicitHeight
                load: view.info.load
            }
            // ---------- Load ----------

            // ---------- Lock Notifications ----------
            LockNotifications {
                anchors {
                    top: load.bottom
                    topMargin: content.gap
                    bottom: parent.bottom
                    right: parent.right
                }
                width: content.side
                apps: view.info.apps
            }
            // ---------- Lock Notifications ----------
        }
        // ---------- Content ----------
    }
    // ---------- Card ----------
}

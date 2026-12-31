// NotificationGroup.qml
// All notifications of one app. Folded up it shows the newest one on a stack,
// a click opens all of them below each other.

// ---------- Imports ----------
import QtQuick
import Quickshell
import Quickshell.Widgets
import qs
import qs.notifications
import qs.settings.controls
// ---------- Imports ----------

Item {
    // ---------- Properties ----------
    id: group
    // ---------- Properties ----------

    // ---------- Interface ----------
    property var notifs: []             // newest first
    property bool unfolded: false
    property var timeTextFor: id => ""
    signal typingStarted()

    readonly property int padding: 12
    readonly property bool foldable: notifs.length > 1
    readonly property bool stacked: foldable && !unfolded
    readonly property bool open: foldable && unfolded    // a single one has nothing to open
    // Edges of the ones below that stick out
    readonly property int layers: stacked ? Math.min(2, notifs.length - 1) : 0

    implicitHeight: box.height + layers * 7
    // ---------- Interface ----------

    // ---------- Stack ----------
    Repeater {
        model: 2

        Rectangle {
            required property int index
            readonly property int depth: 2 - index      // the lowest is drawn first
            visible: group.layers >= depth
            x: depth * 12
            width: group.width - 2 * x
            y: box.height - height + depth * 7
            height: 40
            radius: box.radius
            color: Qt.tint(Theme.surface, Qt.alpha(Theme.text, depth === 1 ? 0.14 : 0.07))
        }
    }

    Rectangle {
        // ---------- Properties ----------
        id: box
        width: parent.width
        height: header.height + cards.height + group.padding * 2 + (group.open ? 6 : -8)
        radius: Theme.corner(20)
        color: Theme.surface
        clip: true
        // ---------- Properties ----------

        // ---------- Height Animation ----------
        Behavior on height {
            NumberAnimation { duration: 200; easing.type: Easing.OutCubic }
        }
        // ---------- Height Animation ----------

        // ---------- Header ----------
        Item {
            // ---------- Properties ----------
            id: header
            anchors {
                top: parent.top
                left: parent.left
                right: parent.right
                margins: group.padding
            }
            height: 38
            // ---------- Properties ----------

            // ---------- Unfold on Click ----------
            MouseArea {
                anchors.fill: parent
                enabled: group.foldable
                cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                onClicked: group.unfolded = !group.unfolded
            }
            // ---------- Unfold on Click ----------

            // ---------- Badge ----------
            Rectangle {
                id: badge
                width: 38
                height: 38
                radius: Theme.corner(19)
                color: Theme.surfaceHi
            }
            // ---------- Badge ----------

            // ---------- Icon ----------
            IconImage {
                id: icon
                anchors.centerIn: badge
                width: 22
                height: 22
                source: NotificationInfo.icon(group.notifs[0])
            }
            // ---------- Icon ----------

            // ---------- Fallback Icon ----------
            // Fallback without an icon: bell
            Text {
                anchors.centerIn: icon
                visible: icon.status !== Image.Ready
                text: "\uf0f3"
                color: Theme.accent
                font.family: Theme.fontIcon
                font.pixelSize: Theme.fontSizeLarge
            }
            // ---------- Fallback Icon ----------

            // ---------- App Name ----------
            SettingsText {
                anchors {
                    left: badge.right
                    leftMargin: 12
                    right: buttons.left
                    rightMargin: 8
                    verticalCenter: parent.verticalCenter
                }
                text: NotificationInfo.appName(group.notifs[0])
                textFormat: Text.PlainText
                elide: Text.ElideRight
                font.weight: Font.DemiBold
            }
            // ---------- App Name ----------

            // ---------- Buttons ----------
            Row {
                id: buttons
                anchors {
                    right: parent.right
                    verticalCenter: parent.verticalCenter
                }
                spacing: 6

                SettingsButton {
                    visible: group.foldable
                    fontFamily: Theme.fontIcon
                    text: group.notifs.length + "  " + (group.unfolded ? "\uf077" : "\uf078")
                    onClicked: group.unfolded = !group.unfolded
                }

                SettingsButton {
                    // Folded up only each card has its x.
                    visible: group.unfolded && group.foldable
                    text: "Clear all"
                    onClicked: {
                        for (const notif of [...group.notifs])
                            notif.dismiss();
                    }
                }
            }
            // ---------- Buttons ----------
        }
        // ---------- Header ----------

        // ---------- Notifications ----------
        Column {
            id: cards
            anchors {
                top: header.bottom
                topMargin: group.open ? 6 : -8
                left: parent.left
                // Folded below the name, unfolded over the whole width
                leftMargin: group.open ? group.padding : badge.width + 6
                right: parent.right
                rightMargin: group.open ? group.padding : 0
            }
            spacing: group.open ? 6 : 0

            Repeater {
                model: ScriptModel {
                    values: group.unfolded ? group.notifs : group.notifs.slice(0, 1)
                }

                NotificationCard {
                    required property var modelData
                    width: cards.width
                    grouped: true
                    notif: modelData
                    timeText: modelData ? group.timeTextFor(modelData.id) : ""
                    color: group.open ? Qt.alpha(Theme.surfaceHi, 0.6) : "transparent"
                    radius: Theme.corner(16)
                    opensGroup: group.stacked
                    ownStrip: group.foldable
                    onOpened: group.unfolded = true
                    // Unfolded, a new notification does not replace this one.
                    onTypingStarted: {
                        group.unfolded = true;
                        group.typingStarted();
                    }
                }
            }
        }
        // ---------- Notifications ----------

        // ---------- Remove Strip ----------
        // A single notification: as high as the whole box, not only its card.
        HoverHandler {
            id: boxHover
        }

        RemoveStrip {
            visible: !group.foldable
            anchors {
                top: parent.top
                bottom: parent.bottom
                right: parent.right
            }
            wide: boxHover.hovered
            corner: box.radius
            onClicked: group.notifs[0]?.dismiss()
        }
        // ---------- Remove Strip ----------
    }
    // ---------- Stack ----------
}

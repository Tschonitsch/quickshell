// NotificationGroup.qml
// All notifications of one app. Folded up it only shows the newest one.

import QtQuick
import Quickshell
import Quickshell.Widgets
import qs
import qs.notifications
import qs.settings.controls

Rectangle {
    id: group

    // ---------- Interface ----------
    property var notifs: []             // newest first
    property bool unfolded: false
    property var timeTextFor: id => ""
    signal typingStarted()

    readonly property int padding: 12
    readonly property bool foldable: notifs.length > 1

    implicitHeight: header.height + cards.height + padding * 2 - 8
    radius: Theme.corner(20)
    color: Theme.surface

    // ---------- Header ----------
    Item {
        id: header
        anchors {
            top: parent.top
            left: parent.left
            right: parent.right
            margins: group.padding
        }
        height: 38

        MouseArea {
            anchors.fill: parent
            enabled: group.foldable
            cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
            onClicked: group.unfolded = !group.unfolded
        }

        Rectangle {
            id: badge
            width: 38
            height: 38
            radius: Theme.corner(19)
            color: Theme.surfaceHi
        }

        IconImage {
            id: icon
            anchors.centerIn: badge
            width: 22
            height: 22
            source: NotificationInfo.icon(group.notifs[0])
        }

        // Fallback without an icon: bell
        Text {
            anchors.centerIn: icon
            visible: icon.status !== Image.Ready
            text: "\uf0f3"
            color: Theme.accent
            font.family: Theme.fontIcon
            font.pixelSize: Theme.fontSizeLarge
        }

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
                fontFamily: Theme.fontIcon
                text: "\uf00d"
                onClicked: {
                    for (const notif of [...group.notifs])
                        notif.dismiss();
                }
            }
        }
    }

    // ---------- Notifications ----------
    Column {
        id: cards
        anchors {
            top: header.bottom
            topMargin: -8
            left: parent.left
            leftMargin: badge.width + 6         // below the name
            right: parent.right
        }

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
                color: "transparent"
                // Unfolded, a new notification does not replace this one.
                onTypingStarted: {
                    group.unfolded = true;
                    group.typingStarted();
                }
            }
        }
    }
}

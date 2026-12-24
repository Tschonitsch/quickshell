// NotificationCenterView.qml
// Content of the notification center: header with "Do Not Disturb" and
// "Clear all", below it all notifications, newest first.

import QtQuick
import Quickshell
import qs
import qs.notifications

Rectangle {
    id: view

    // ---------- Interface ----------
    property var notifs: []             // newest first
    property bool dnd: false
    property int maxListHeight: 560
    property var timeTextFor: id => ""
    signal dndToggled()
    signal clearRequested()

    readonly property int padding: 16

    implicitWidth: 412
    implicitHeight: header.height + body.height + padding * 3
    radius: 32
    color: Theme.bg

    // ---------- Round Header Button ----------
    component HeaderButton: Rectangle {
        id: headerButton
        property string icon
        property bool checked: false
        signal clicked()
        readonly property bool lit: checked || headerMouse.containsMouse

        width: 40
        height: 40
        radius: Theme.corner(20)
        color: lit ? Theme.accent : Theme.surfaceHi

        Behavior on color {
            ColorAnimation { duration: Theme.animMed }
        }

        Text {
            anchors.centerIn: parent
            text: headerButton.icon
            color: headerButton.lit ? Theme.accentText : Theme.text
            font.family: Theme.fontIcon
            font.pixelSize: Theme.fontSizeXL
        }

        MouseArea {
            id: headerMouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: headerButton.clicked()
        }
    }

    // ---------- Header ----------
    Item {
        id: header
        anchors {
            top: parent.top
            left: parent.left
            right: parent.right
            margins: view.padding
        }
        height: 40

        Text {
            anchors {
                left: parent.left
                leftMargin: 8
                verticalCenter: parent.verticalCenter
            }
            text: "Notifications"
            color: Theme.text
            font.family: Theme.fontMono
            font.pixelSize: Theme.fontSizeXL
            font.weight: Font.Bold
        }

        Row {
            anchors.right: parent.right
            spacing: 8

            // Do Not Disturb: crossed-out bell while active
            HeaderButton {
                icon: view.dnd ? "\uf1f6" : "\uf0f3"
                checked: view.dnd
                onClicked: view.dndToggled()
            }

            // Clear all
            HeaderButton {
                visible: view.notifs.length > 0
                icon: "\uf1f8"
                onClicked: view.clearRequested()
            }
        }
    }

    // ---------- List ----------
    Item {
        id: body
        anchors {
            top: header.bottom
            topMargin: view.padding
            left: parent.left
            right: parent.right
            leftMargin: view.padding
            rightMargin: view.padding
        }
        height: view.notifs.length > 0
            ? Math.min(list.contentHeight, view.maxListHeight) : 96

        Text {
            anchors.centerIn: parent
            visible: view.notifs.length === 0
            text: "No notifications"
            color: Theme.textMuted
            font.family: Theme.fontMono
            font.pixelSize: Theme.fontSizeNormal
        }

        ListView {
            id: list
            anchors.fill: parent
            clip: true
            spacing: 8
            boundsBehavior: Flickable.StopAtBounds
            model: ScriptModel {
                values: view.notifs
            }
            delegate: NotificationCard {
                required property var modelData
                width: ListView.view.width
                notif: modelData
                timeText: modelData ? view.timeTextFor(modelData.id) : ""
                color: Theme.surface
            }
        }
    }
}

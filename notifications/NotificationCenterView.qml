// NotificationCenterView.qml
// Content of the notification center: header with settings and "Clear all",
// Do Not Disturb, below it all notifications in groups per app, the newest group first.

import QtQuick
import Quickshell
import qs
import qs.notifications
import qs.settings.controls

Item {
    id: view

    // ---------- Interface ----------
    property var notifs: []             // newest first
    property var timeTextFor: id => ""
    signal clearRequested()
    signal settingsRequested()
    signal typingStarted()              // a reply needs the keyboard

    readonly property int padding: 16
    readonly property var groups: {
        const found = new Map();
        for (const notif of notifs) {
            const name = NotificationInfo.appName(notif);
            found.set(name, [...(found.get(name) ?? []), notif]);
        }
        return found;
    }

    implicitWidth: 480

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

        SettingsText {
            anchors {
                left: parent.left
                leftMargin: 8
                verticalCenter: parent.verticalCenter
            }
            text: "Notifications"
            font.pixelSize: Theme.fontSizeXL
            font.weight: Font.Bold
        }

        Row {
            anchors {
                right: parent.right
                verticalCenter: parent.verticalCenter
            }
            spacing: 8

            SettingsButton {
                fontFamily: Theme.fontIcon
                text: "\uf1f8"
                enabled: view.notifs.length > 0
                onClicked: view.clearRequested()
            }

            SettingsButton {
                text: "\uf013  Settings"
                onClicked: view.settingsRequested()
            }
        }
    }

    // ---------- Do Not Disturb ----------
    DndCard {
        id: dnd
        anchors {
            top: header.bottom
            topMargin: 12
            left: header.left
            right: header.right
        }
    }

    // ---------- Groups ----------
    Flickable {
        id: list
        anchors {
            top: dnd.bottom
            topMargin: 12
            bottom: parent.bottom
            bottomMargin: view.padding
            left: header.left
            right: header.right
        }
        clip: true
        contentHeight: column.height
        boundsBehavior: Flickable.StopAtBounds

        Column {
            id: column
            width: parent.width
            spacing: 12

            Repeater {
                model: ScriptModel {
                    values: [...view.groups.keys()]
                }

                NotificationGroup {
                    required property string modelData
                    width: column.width
                    notifs: view.groups.get(modelData) ?? []
                    timeTextFor: view.timeTextFor
                    onTypingStarted: view.typingStarted()
                }
            }
        }
    }

    SettingsText {
        anchors.centerIn: list
        visible: view.notifs.length === 0
        text: "No notifications"
        color: Theme.textMuted
    }
}

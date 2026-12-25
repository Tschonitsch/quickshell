// QuickNotifications.qml
// All notifications, newest first. Fills the height it gets.

import QtQuick
import Quickshell
import qs
import qs.notifications
import qs.settings.controls

Item {
    id: view
    readonly property var entries: [...NotificationService.notifications].reverse()

    // ---------- Header ----------
    Item {
        id: header
        width: parent.width
        height: clear.height

        SettingsText {
            x: 4
            anchors.verticalCenter: parent.verticalCenter
            text: "Notifications"
            color: Theme.accent
            font.weight: Font.Bold
        }

        SettingsButton {
            id: clear
            visible: view.entries.length > 0
            anchors.right: parent.right
            text: "Clear all"
            onClicked: NotificationService.clearAll()
        }
    }

    // ---------- List ----------
    SettingsText {
        visible: view.entries.length === 0
        anchors.centerIn: list
        text: "No notifications"
        color: Theme.textMuted
    }

    ListView {
        id: list
        anchors {
            top: header.bottom
            topMargin: 10
            bottom: parent.bottom
            left: parent.left
            right: parent.right
        }
        clip: true
        spacing: 8
        boundsBehavior: Flickable.StopAtBounds
        model: ScriptModel {
            values: view.entries
        }
        delegate: NotificationCard {
            required property var modelData
            width: ListView.view.width
            notif: modelData
            timeText: modelData ? NotificationService.relativeTime(modelData.id) : ""
            color: Theme.surface
        }
    }
}

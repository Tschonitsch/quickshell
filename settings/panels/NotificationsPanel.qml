// NotificationsPanel.qml
// Settings for popups and the notification center.

import QtQuick
import Quickshell
import qs.config
import qs.notifications
import qs.settings.controls

Column {
    id: panel
    spacing: 12

    readonly property var settings: Config.notifications
    readonly property int count: NotificationService.notifications.length

    // ---------- General ----------
    SettingsCard {
        title: "General"

        SettingsRow {
            label: "Do Not Disturb"
            description: "Hide popups. Critical notifications still appear."

            SettingsSwitch {
                checked: panel.settings.doNotDisturb
                onToggled: NotificationService.toggleDnd()
            }
        }
    }

    // ---------- Popups ----------
    SettingsCard {
        title: "Popups"

        SettingsRow {
            label: "Duration"
            description: "Used when an app does not set its own."

            SettingsStepper {
                from: 1
                to: 30
                suffix: " s"
                value: panel.settings.popupSeconds
                onMoved: value => panel.settings.popupSeconds = value
            }
        }

        SettingsRow {
            label: "Maximum visible"
            description: "Older popups move to the notification center."

            SettingsStepper {
                from: 1
                to: 8
                value: panel.settings.maxPopups
                onMoved: value => panel.settings.maxPopups = value
            }
        }

        SettingsRow {
            label: "Monitor"
            description: "Where new popups appear."

            SettingsChoice {
                value: panel.settings.monitor
                options: [{ label: "Focused", value: "" }].concat(
                    Quickshell.screens.map(screen => ({ label: screen.name, value: screen.name })))
                onSelected: value => panel.settings.monitor = value
            }
        }

        SettingsRow {
            label: "Preview"
            description: "Send a test notification."

            SettingsButton {
                text: "Send"
                onClicked: Quickshell.execDetached(["notify-send", "--app-name=Quickshell",
                    "Test notification", "This is what your popups look like."])
            }
        }
    }

    // ---------- History ----------
    SettingsCard {
        title: "History"

        SettingsRow {
            label: "Notification center"
            description: panel.count === 1 ? "1 notification" : panel.count + " notifications"

            Row {
                spacing: 6

                SettingsButton {
                    text: "Open"
                    onClicked: NotificationService.centerRequested()
                }

                SettingsButton {
                    text: "Clear all"
                    enabled: panel.count > 0
                    onClicked: NotificationService.clearAll()
                }
            }
        }
    }
}

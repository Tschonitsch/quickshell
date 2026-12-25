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

    function preview(title, text, options) {
        Quickshell.execDetached(["notify-send", "--app-name=Quickshell", ...options, title, text]);
    }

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
    }

    // ---------- Sound ----------
    SettingsCard {
        title: "Sound"

        SettingsRow {
            label: "Play a sound"
            description: "Not for low urgency or during Do Not Disturb."

            SoundChoice { options: [{ label: "Off", value: "" }] }
        }

        SettingsRow {
            label: "Ocean"

            SoundChoice {
                options: [
                    { label: "Message", value: "ocean/message-new-instant.oga" },
                    { label: "Mail", value: "ocean/message-new-email.oga" },
                    { label: "Info", value: "ocean/dialog-information.oga" },
                    { label: "Bell", value: "ocean/bell-window-system.oga" }
                ]
            }
        }

        SettingsRow {
            label: "COSMIC"

            SoundChoice {
                options: [
                    { label: "Message", value: "cosmic/message-new-instant.oga" },
                    { label: "Short", value: "cosmic/message.oga" },
                    { label: "Done", value: "cosmic/complete.oga" }
                ]
            }
        }

        SettingsRow {
            label: "elementary"

            SoundChoice {
                options: [
                    { label: "Bell", value: "elementary/bell.wav" },
                    { label: "Info", value: "elementary/dialog-information.oga" }
                ]
            }
        }

        SettingsRow {
            label: "Classic"

            SoundChoice {
                readonly property string folder: "/usr/share/sounds/freedesktop/stereo/"
                options: [
                    { label: "Chime", value: folder + "message-new-instant.oga" },
                    { label: "Short", value: folder + "message.oga" },
                    { label: "Bell", value: folder + "bell.oga" },
                    { label: "Done", value: folder + "complete.oga" }
                ]
            }
        }

        SettingsRow {
            label: "Volume"
            enabled: panel.settings.sound !== ""

            SettingsStepper {
                from: 1
                to: 10
                value: panel.settings.soundVolume
                text: value * 10 + " %"
                onMoved: value => {
                    panel.settings.soundVolume = value;
                    NotificationService.playSound();
                }
            }
        }
    }

    // ---------- Preview ----------
    SettingsCard {
        title: "Preview"

        SettingsRow {
            label: "Urgency"
            description: "Urgent ones stay until you close them and ignore Do Not Disturb."

            Row {
                spacing: 6

                SettingsButton {
                    text: "Low"
                    onClicked: panel.preview("Low", "For things that can wait.", ["--urgency=low"])
                }

                SettingsButton {
                    text: "Normal"
                    onClicked: panel.preview("Normal", "This is what most notifications look like.", [])
                }

                SettingsButton {
                    text: "Urgent"
                    onClicked: panel.preview("Urgent", "Stays until you close it.", ["--urgency=critical"])
                }
            }
        }

        SettingsRow {
            label: "Content"
            description: "What apps can add."

            Row {
                spacing: 6

                SettingsButton {
                    text: "Buttons"
                    onClicked: panel.preview("Buttons", "Both only close this notification.",
                        ["--action=yes=Yes", "--action=no=No"])
                }

                SettingsButton {
                    text: "Picture"
                    onClicked: panel.preview("Picture", "Messages often bring one along.",
                        ["--hint=string:image-path:" + Quickshell.shellPath("settings/assets/preview.svg")])
                }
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

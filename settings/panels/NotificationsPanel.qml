// NotificationsPanel.qml
// Settings for popups and the notification center.

// ---------- Imports ----------
import QtQuick
import Quickshell
import qs.config
import qs.notifications
import qs.settings.controls
// ---------- Imports ----------

Column {
    // ---------- Properties ----------
    id: panel
    spacing: 12

    readonly property var settings: Config.notifications
    readonly property int count: NotificationService.notifications.length
    // ---------- Properties ----------

    // ---------- Preview ----------
    function preview(title, text, options) {
        Quickshell.execDetached(["notify-send", "--app-name=Quickshell", ...options, title, text]);
    }
    // ---------- Preview ----------

    // ---------- General ----------
    SettingsCard {
        icon: "\udb81\ude2e"
        title: "General"

        SettingsRow {
            icon: "\udb82\ude91"
            label: "Do Not Disturb"
            description: "Hide popups. Critical notifications still appear."

            SettingsSwitch {
                checked: panel.settings.doNotDisturb
                onToggled: NotificationService.toggleDnd()
            }
        }
    }
    // ---------- General ----------

    // ---------- Popups ----------
    SettingsCard {
        icon: "\udb80\udf65"
        title: "Popups"

        SettingsRow {
            icon: "\udb81\udd1b"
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
            icon: "\udb82\uddfe"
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
            icon: "\udb80\udf79"
            label: "Monitor"
            description: "Where new popups appear."

            SettingsChoice {
                value: panel.settings.monitor
                options: [{ label: "Focused", value: "" }].concat(
                    Screens.shown.map(screen => ({ label: screen.name, value: screen.name })))
                onSelected: value => panel.settings.monitor = value
            }
        }
    }
    // ---------- Popups ----------

    // ---------- Sound ----------
    SettingsCard {
        // ---------- Properties ----------
        icon: "\udb81\udd7e"
        title: "Sound"
        // ---------- Properties ----------

        // ---------- Settings Row: Play a sound ----------
        SettingsRow {
            icon: "\udb81\udd7e"
            label: "Play a sound"
            description: "Not for low urgency or during Do Not Disturb."

            SoundChoice { options: [{ label: "Off", value: "" }] }
        }
        // ---------- Settings Row: Play a sound ----------

        // ---------- Settings Row: Ocean ----------
        SettingsRow {
            icon: "\udb81\udf8d"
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
        // ---------- Settings Row: Ocean ----------

        // ---------- Settings Row: COSMIC ----------
        SettingsRow {
            icon: "\udb85\udcdf"
            label: "COSMIC"

            SoundChoice {
                options: [
                    { label: "Message", value: "cosmic/message-new-instant.oga" },
                    { label: "Short", value: "cosmic/message.oga" },
                    { label: "Done", value: "cosmic/complete.oga" }
                ]
            }
        }
        // ---------- Settings Row: COSMIC ----------

        // ---------- Settings Row: elementary ----------
        SettingsRow {
            icon: "\udb80\udf2a"
            label: "elementary"

            SoundChoice {
                options: [
                    { label: "Bell", value: "elementary/bell.wav" },
                    { label: "Info", value: "elementary/dialog-information.oga" }
                ]
            }
        }
        // ---------- Settings Row: elementary ----------

        // ---------- Settings Row: Classic ----------
        SettingsRow {
            icon: "\udb80\udf87"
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
        // ---------- Settings Row: Classic ----------

        // ---------- Settings Row: Volume ----------
        SettingsRow {
            icon: "\udb81\udd7e"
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
        // ---------- Settings Row: Volume ----------
    }
    // ---------- Sound ----------

    // ---------- Preview ----------
    SettingsCard {
        icon: "\udb80\ude08"
        title: "Preview"

        SettingsRow {
            icon: "\udb81\uddd6"
            label: "Urgency"
            description: "Urgent ones stay until you close them and ignore Do Not Disturb."

            Row {
                spacing: 6

                SettingsButton {
                    icon: "\udb80\udc45"
                    text: "Low"
                    onClicked: panel.preview("Low", "For things that can wait.", ["--urgency=low"])
                }

                SettingsButton {
                    icon: "\udb80\udf74"
                    text: "Normal"
                    onClicked: panel.preview("Normal", "This is what most notifications look like.", [])
                }

                SettingsButton {
                    icon: "\udb80\udc26"
                    text: "Urgent"
                    onClicked: panel.preview("Urgent", "Stays until you close it.", ["--urgency=critical"])
                }
            }
        }

        SettingsRow {
            icon: "\udb82\udded"
            label: "Content"
            description: "What apps can add."

            Row {
                spacing: 6

                SettingsButton {
                    icon: "\udb84\udea8"
                    text: "Buttons"
                    onClicked: panel.preview("Buttons", "Both only close this notification.",
                        ["--action=yes=Yes", "--action=no=No"])
                }

                SettingsButton {
                    icon: "\udb82\udd76"
                    text: "Picture"
                    onClicked: panel.preview("Picture", "Messages often bring one along.",
                        ["--hint=string:image-path:" + Quickshell.shellPath("settings/assets/preview.svg")])
                }
            }
        }
    }
    // ---------- Preview ----------

    // ---------- History ----------
    SettingsCard {
        icon: "\udb80\udeda"
        title: "History"

        SettingsRow {
            icon: "\udb80\udc9c"
            label: "Notification center"
            description: panel.count === 1 ? "1 notification" : panel.count + " notifications"

            Row {
                spacing: 6

                SettingsButton {
                    icon: "\udb80\udfcc"
                    text: "Open"
                    onClicked: NotificationService.centerRequested()
                }

                SettingsButton {
                    icon: "\udb83\udc62"
                    text: "Clear all"
                    enabled: panel.count > 0
                    onClicked: NotificationService.clearAll()
                }
            }
        }
    }
    // ---------- History ----------
}

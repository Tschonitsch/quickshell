// LockPanel.qml
// When the screen is locked.

// ---------- Imports ----------
import QtQuick
import qs.config
import qs.hypr
import qs.settings.controls
// ---------- Imports ----------

Column {
    // ---------- Properties ----------
    id: panel
    spacing: 12
    readonly property var settings: Config.lock
    // ---------- Properties ----------

    // ---------- Automatic ----------
    SettingsCard {
        icon: "\udb82\udd7f"
        title: "Automatic lock"

        SettingsRow {
            icon: "\udb81\udd1b"
            label: "Lock after"
            description: "Minutes without mouse or keyboard. Never in game mode."

            SettingsChoice {
                value: panel.settings.minutes
                options: [0, 1, 5, 10, 15, 30, 60].map(minutes =>
                    ({ label: minutes === 0 ? "Never" : String(minutes), value: minutes }))
                onSelected: value => panel.settings.minutes = value
            }
        }

        SettingsRow {
            icon: "\udb80\udd50"
            label: "Exact time"
            description: "For any other number of minutes."

            SettingsStepper {
                from: 0
                to: 240
                text: value === 0 ? "Never" : value + " min"
                value: panel.settings.minutes
                onMoved: value => panel.settings.minutes = value
            }
        }

        SettingsRow {
            icon: "\udb82\udfdc"
            label: "Wait for videos"
            description: "Stay unlocked while a program keeps the screen awake."

            SettingsSwitch {
                checked: panel.settings.waitForVideos
                onToggled: panel.settings.waitForVideos = !checked
            }
        }
    }
    // ---------- Automatic ----------

    // ---------- Now ----------
    SettingsCard {
        icon: "\udb80\udf3e"
        title: "Lock now"

        SettingsRow {
            icon: "\udb80\udf3e"
            label: "Lock the screen"
            description: "Unlock it with your user password."

            SettingsButton {
                icon: "\udb80\udf3e"
                text: "Lock"
                onClicked: ScreenLock.lock()
            }
        }
    }
    // ---------- Now ----------
}

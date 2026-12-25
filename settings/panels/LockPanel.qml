// LockPanel.qml
// When the screen is locked.

import QtQuick
import qs.config
import qs.hypr
import qs.settings.controls

Column {
    id: panel
    spacing: 12
    readonly property var settings: Config.lock

    // ---------- Automatic ----------
    SettingsCard {
        title: "Automatic lock"

        SettingsRow {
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
            label: "Wait for videos"
            description: "Stay unlocked while a program keeps the screen awake."

            SettingsSwitch {
                checked: panel.settings.waitForVideos
                onToggled: panel.settings.waitForVideos = !checked
            }
        }
    }

    // ---------- Now ----------
    SettingsCard {
        title: "Lock now"

        SettingsRow {
            label: "Lock the screen"
            description: "Unlock it with your user password."

            SettingsButton {
                text: "Lock"
                onClicked: ScreenLock.lock()
            }
        }
    }
}

// NightLightPanel.qml
// When the night light is on and how strong it is.

import QtQuick
import qs
import qs.config
import qs.hypr
import qs.settings.controls

Column {
    id: panel
    spacing: 12
    readonly property var settings: Config.nightLight

    // ---------- Now ----------
    SettingsCard {
        title: "Night light"

        SettingsRow {
            label: "On now"
            description: NightLight.error !== "" ? NightLight.error
                : "Until the times below switch it again."

            SettingsSwitch {
                checked: NightLight.active
                onToggled: NightLight.toggle()
            }
        }
    }

    // ---------- Strength ----------
    SettingsCard {
        title: "Strength"

        SettingsText {
            width: parent.width
            text: "How warm the colors get: " + NightLight.temperature + " K. Turn it on to see it."
            color: Theme.textMuted
            font.pixelSize: Theme.fontSizeSmall
            wrapMode: Text.Wrap
        }

        SettingsSlider {
            value: panel.settings.strength
            onMoved: value => panel.settings.strength = Math.round(value / 5) * 5
        }
    }

    // ---------- Times ----------
    SettingsCard {
        title: "Automatic"

        SettingsRow {
            label: "Turn on by time"
            description: "On and off every day at the times below."

            SettingsSwitch {
                checked: panel.settings.scheduled
                onToggled: panel.settings.scheduled = !checked
            }
        }

        SettingsRow {
            label: "From"

            SettingsStepper {
                from: 0
                to: 95                          // quarter hours
                value: Math.round(panel.settings.from / 15)
                text: TimeText.fromMinutes(panel.settings.from)
                onMoved: value => panel.settings.from = value * 15
            }
        }

        SettingsRow {
            label: "Until"

            SettingsStepper {
                from: 0
                to: 95
                value: Math.round(panel.settings.to / 15)
                text: TimeText.fromMinutes(panel.settings.to)
                onMoved: value => panel.settings.to = value * 15
            }
        }
    }
}

// AppearancePanel.qml
// Settings for the look of the desktop. Add further ones as another
// SettingsRow, or as a new SettingsCard for a new topic.

import QtQuick
import qs
import qs.config
import qs.settings.controls
import qs.wallpaper

Column {
    spacing: 12

    // ---------- Colors ----------
    SettingsCard {
        title: "Colors"

        SettingsRow {
            label: "Mode"
            description: "Generates the colors of the current wallpaper again."

            SettingsChoice {
                options: Appearance.modes
                value: Appearance.mode
                onSelected: value => Appearance.setMode(value)
            }
        }
    }

    // ---------- Text ----------
    SettingsCard {
        title: "Text"

        SettingsRow {
            label: "Font size"
            description: "Applies to the whole shell, large headings stay as they are."

            SettingsStepper {
                value: Theme.fontSizeNormal
                from: 11
                to: 17
                suffix: " px"
                onMoved: value => Config.appearance.fontSize = value
            }
        }

        SettingsText {
            text: "Font"
        }

        // Each button is written in its own font.
        Flow {
            width: parent.width
            spacing: 6

            Repeater {
                model: [
                    { label: "JetBrains Mono", value: "JetBrainsMono Nerd Font" },
                    { label: "JetBrains Mono NL", value: "JetBrainsMonoNL Nerd Font" },
                    { label: "Adwaita Mono", value: "Adwaita Mono" },
                    { label: "Liberation Mono", value: "Liberation Mono" }
                ]

                SettingsButton {
                    required property var modelData
                    text: modelData.label
                    fontFamily: modelData.value
                    selected: Config.appearance.font === modelData.value
                    onClicked: Config.appearance.font = modelData.value
                }
            }
        }

        SettingsText {
            width: parent.width
            wrapMode: Text.Wrap
            text: "The quick brown fox jumps over the lazy dog. 0O 1lI != >="
            color: Theme.textMuted
        }
    }

    // ---------- Shapes ----------
    SettingsCard {
        title: "Shapes"

        SettingsRow {
            label: "Corners"
            description: "Cards and buttons."

            SettingsChoice {
                options: [
                    { label: "Square", value: "square" },
                    { label: "Small", value: "small" },
                    { label: "Medium", value: "medium" },
                    { label: "Round", value: "round" }
                ]
                value: Config.appearance.corners
                onSelected: value => Config.appearance.corners = value
            }
        }
    }
}

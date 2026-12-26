// AppearancePanel.qml
// Settings for the look of the desktop. Add further ones as another
// SettingsRow, or as a new SettingsCard for a new topic.

import QtQuick
import qs
import qs.config
import qs.hypr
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

        SettingsRow {
            label: "Scheme"
            description: "How Matugen picks the colors from the wallpaper."
        }

        Flow {
            width: parent.width
            spacing: 6

            Repeater {
                model: Appearance.schemes

                SettingsButton {
                    required property string modelData
                    // "scheme-fruit-salad" is shown as "Fruit Salad"
                    text: modelData.split("-").slice(1)
                        .map(word => word[0].toUpperCase() + word.slice(1)).join(" ")
                    selected: Appearance.scheme === modelData
                    onClicked: Appearance.setScheme(modelData)
                }
            }
        }
    }

    // ---------- Clock ----------
    SettingsCard {
        title: "Clock"

        SettingsRow {
            label: "Time format"
            description: "For every clock and time shown in the shell."

            SettingsChoice {
                options: [{ label: "24 hours", value: false }, { label: "12 hours", value: true }]
                value: Config.appearance.hour12
                onSelected: value => Config.appearance.hour12 = value
            }
        }
    }

    // ---------- Game Mode ----------
    SettingsCard {
        title: "Game Mode"

        SettingsRow {
            label: "Game mode"
            description: GameMode.error !== "" ? GameMode.error
                : "Turns off the animations and blur of Hyprland. Also on Super + Shift + G."

            SettingsSwitch {
                checked: GameMode.active
                enabled: !GameMode.busy
                onToggled: GameMode.toggle()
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
            description: "Cards, buttons, menus, the screen frame and all windows."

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

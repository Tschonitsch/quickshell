// AppearancePanel.qml
// Settings for the look of the desktop. Add further ones as another
// SettingsRow, or as a new SettingsCard for a new topic.

// ---------- Imports ----------
import QtQuick
import qs
import qs.config
import qs.hypr
import qs.settings.controls
import qs.wallpaper
// ---------- Imports ----------

Column {
    // ---------- Properties ----------
    spacing: 12
    // ---------- Properties ----------

    // ---------- Colors ----------
    SettingsCard {
        title: "Colors"
        icon: "\udb80\udfd8"

        SettingsRow {
            icon: "\udb81\udd0e"
            label: "Mode"
            description: "Generates the colors of the current wallpaper again."

            SettingsChoice {
                options: Appearance.modes.map(mode => Object.assign(
                    { icon: mode.value === "dark" ? "\udb81\udd94" : "\udb81\udd99" }, mode))
                value: Appearance.mode
                onSelected: value => Appearance.setMode(value)
            }
        }

        SettingsRow {
            icon: "\udb82\udcb5"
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
    // ---------- Colors ----------

    // ---------- Top Bar ----------
    SettingsCard {
        // ---------- Properties ----------
        title: "Top Bar"
        icon: "\udb85\udd13"
        // ---------- Properties ----------

        // ---------- Settings Row: Rings ----------
        SettingsRow {
            icon: "\udb82\udea2"
            label: "Rings"
            description: "Around the status icons on the right, filled as far as their state."

            SettingsSwitch {
                checked: Config.bar.rings
                onToggled: Config.bar.rings = !Config.bar.rings
            }
        }
        // ---------- Settings Row: Rings ----------

        // ---------- Settings Row: Numbers ----------
        SettingsRow {
            icon: "\udb80\udfa0"
            label: "Numbers"
            description: "The state next to each icon."

            SettingsSwitch {
                checked: Config.bar.numbers
                onToggled: Config.bar.numbers = !Config.bar.numbers
            }
        }
        // ---------- Settings Row: Numbers ----------

        // ---------- Settings Row: Windows of all monitors ----------
        SettingsRow {
            icon: "\udb80\udf79"
            label: "Windows of all monitors"
            description: "In the list below the program name. Off: only those of that monitor."

            SettingsSwitch {
                checked: Config.bar.allWindows
                onToggled: Config.bar.allWindows = !Config.bar.allWindows
            }
        }
        // ---------- Settings Row: Windows of all monitors ----------

        // ---------- Settings Row: Menu animation ----------
        SettingsRow {
            icon: "\udb81\udc0a"
            label: "Menu animation"
            description: "How the panels of the bar, the side menus and the launcher open."
        }
        // ---------- Settings Row: Menu animation ----------

        // ---------- Animation Choices ----------
        Flow {
            width: parent.width
            spacing: 6

            Repeater {
                model: [
                    { label: "Slide", value: "slide" },
                    { label: "Genie", value: "genie" },
                    { label: "Drop", value: "drop" },
                    { label: "Rubber band", value: "rubber" },
                    { label: "Capsule", value: "capsule" },
                    { label: "Blocks", value: "blocks" },
                    { label: "Ink", value: "ink" }
                ]

                SettingsButton {
                    required property var modelData
                    text: modelData.label
                    selected: Config.bar.animation === modelData.value
                    onClicked: Config.bar.animation = modelData.value
                }
            }
        }
        // ---------- Animation Choices ----------

        // ---------- Settings Row: Animation speed ----------
        SettingsRow {
            icon: "\udb81\udcc5"
            label: "Animation speed"
            description: "Of the panels of the bar, the side menus and the launcher."

            SettingsChoice {
                options: [{ label: "0.5×", value: 0.5 }, { label: "0.75×", value: 0.75 },
                    { label: "1×", value: 1 }, { label: "1.5×", value: 1.5 }, { label: "2×", value: 2 }]
                value: Config.bar.animationSpeed
                onSelected: value => Config.bar.animationSpeed = value
            }
        }
        // ---------- Settings Row: Animation speed ----------
    }
    // ---------- Top Bar ----------

    // ---------- Clock ----------
    SettingsCard {
        title: "Clock"
        icon: "\udb80\udd50"

        SettingsRow {
            icon: "\udb85\udc78"
            label: "Time format"
            description: "For every clock and time shown in the shell."

            SettingsChoice {
                options: [{ label: "24 hours", value: false }, { label: "12 hours", value: true }]
                value: Config.appearance.hour12
                onSelected: value => Config.appearance.hour12 = value
            }
        }
    }
    // ---------- Clock ----------

    // ---------- Game Mode ----------
    SettingsCard {
        title: "Game Mode"
        icon: "\udb80\ude97"

        SettingsRow {
            icon: "\udb80\ude97"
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
    // ---------- Game Mode ----------

    // ---------- Text ----------
    SettingsCard {
        title: "Text"
        icon: "\udb81\uded6"

        SettingsRow {
            icon: "\udb80\ude7f"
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

        SettingsRow {
            icon: "\udb81\uded6"
            label: "Font"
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
    // ---------- Text ----------

    // ---------- Shapes ----------
    SettingsCard {
        title: "Shapes"
        icon: "\udb82\udc31"

        SettingsRow {
            icon: "\udb81\ude07"
            label: "Corners"
            description: "Cards, buttons, menus, the screen frame and all windows."

            SettingsChoice {
                options: [
                    { label: "Square", value: "square", icon: "\udb81\udf63" },
                    { label: "Small", value: "small", icon: "\udb85\udcfc" },
                    { label: "Medium", value: "medium", icon: "\udb85\udcfc" },
                    { label: "Round", value: "round", icon: "\udb81\udf66" }
                ]
                value: Config.appearance.corners
                onSelected: value => Config.appearance.corners = value
            }
        }
    }
    // ---------- Shapes ----------
}

// KeybindsPanel.qml
// All shortcuts in two tabs: those of Hyprland and those of Quickshell.

import QtQuick
import qs
import qs.settings.controls
import qs.settings.panels

Column {
    id: panel
    spacing: 14
    property int tab: 0

    KeybindStore {
        id: store
    }

    // ---------- Keys Inside of Quickshell ----------
    // Handled by the windows themselves, so they cannot be read from anywhere.
    // Change them here as well when a window gets other keys.
    readonly property var windowKeys: [
        { title: "Launcher", binds: [
            { text: "Next app", keys: ["Down"] },
            { text: "Next app", keys: ["Tab"] },
            { text: "Previous app", keys: ["Up"] },
            { text: "Previous app", keys: ["Shift", "Tab"] },
            { text: "Start app", keys: ["Enter"] },
            { text: "Close", keys: ["Esc"] }
        ] },
        { title: "Wallpaper Switcher", binds: [
            { text: "Previous wallpaper", keys: ["Left"] },
            { text: "Previous wallpaper", keys: ["H"] },
            { text: "Next wallpaper", keys: ["Right"] },
            { text: "Next wallpaper", keys: ["L"] },
            { text: "First wallpaper", keys: ["Home"] },
            { text: "Last wallpaper", keys: ["End"] },
            { text: "Use wallpaper", keys: ["Enter"] },
            { text: "Use wallpaper", keys: ["Space"] },
            { text: "Toggle favorite", keys: ["F"] },
            { text: "Close", keys: ["Esc"] }
        ] },
        { title: "AI Chat", binds: [
            { text: "Send message", keys: ["Enter"] },
            { text: "New line", keys: ["Shift", "Enter"] },
            { text: "Go back", keys: ["Esc"] }
        ] },
        { title: "Settings and Notification Center", binds: [
            { text: "Close", keys: ["Esc"] }
        ] }
    ]

    // ---------- Tabs ----------
    Row {
        spacing: 6

        Repeater {
            model: ["Hyprland", "Quickshell"]

            SettingsButton {
                required property string modelData
                required property int index
                text: modelData
                selected: panel.tab === index
                onClicked: panel.tab = index
            }
        }
    }

    SettingsText {
        visible: store.error !== ""
        text: store.error
        color: Theme.textMuted
    }

    // ---------- Hyprland ----------
    Column {
        visible: panel.tab === 0
        width: parent.width
        spacing: 12

        Repeater {
            model: store.groups

            KeybindCard {
                required property string modelData
                title: modelData
                binds: store.binds.filter(bind => bind.group === modelData)
                visible: binds.length > 0
            }
        }
    }

    // ---------- Quickshell ----------
    Column {
        visible: panel.tab === 1
        width: parent.width
        spacing: 12

        KeybindCard {
            title: "Everywhere"
            binds: store.binds.filter(bind => bind.quickshell)
            visible: binds.length > 0
        }

        Repeater {
            model: panel.windowKeys

            KeybindCard {
                required property var modelData
                title: modelData.title
                binds: modelData.binds
            }
        }
    }
}

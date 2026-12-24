// SettingsRegistry.qml
// List of all pages in the settings window.
//
// Add a page:
//   1. Create panels/MyPanel.qml with a Column as root. The window sets the
//      width, the height comes from implicitHeight. Ready-made building blocks
//      are in controls/ (card, row, switch, stepper, choice, button).
//   2. Add another SettingsPage block below. The search finds its titles, labels
//      and descriptions by itself, "keywords" are additional words.
// Pages with the same group are listed together below its header, pages without
// one stand on their own. Icons of the groups are in groupIcons.
// Sidebar entry, heading and scrolling come for free. Values that should be
// saved belong in config/Config.qml.

pragma Singleton

import QtQuick
import Quickshell
import qs.settings.panels

Singleton {
    // ---------- Groups ----------
    readonly property var groupIcons: ({ "Settings": "\uf013" })

    // ---------- Pages ----------
    readonly property list<SettingsPage> pages: [
        // ---------- System Info ----------
        SettingsPage {
            title: "System Info"
            icon: "\uf05a"
            keywords: "computer hardware cpu gpu memory ram disk kernel uptime os prozessor speicher festplatte bildschirm monitor"
            group: "Settings"
            content: Component { SystemInfoPanel {} }
        },

        // ---------- Displays ----------
        SettingsPage {
            title: "Displays"
            icon: "\uf108"
            keywords: "monitor screen resolution refresh rate hertz hz scale rotation position hyprland bildschirm auflösung drehen skalierung anordnung"
            group: "Settings"
            content: Component { DisplaysPanel {} }
        },

        // ---------- Appearance ----------
        SettingsPage {
            title: "Appearance"
            icon: "\uf1fc"
            keywords: "theme design look font text dark light mode colors aussehen farben schrift hell dunkel ecken"
            group: "Settings"
            content: Component { AppearancePanel {} }
        },

        // ---------- Notifications ----------
        SettingsPage {
            title: "Notifications"
            icon: "\uf0f3"
            keywords: "alerts messages popups dnd benachrichtigungen nicht stören"
            group: "Settings"
            content: Component { NotificationsPanel {} }
        },

        // ---------- Audio ----------
        SettingsPage {
            title: "Audio"
            icon: "\uf028"
            keywords: "sound volume microphone speaker headphones mute lautstärke ton mikrofon kopfhörer lautsprecher programme stumm"
            group: "Settings"
            content: Component { AudioPanel {} }
        },

        // ---------- Bluetooth ----------
        SettingsPage {
            title: "Bluetooth"
            icon: "\uf293"
            keywords: "wireless devices pair geräte koppeln"
            group: "Settings"
            content: Component { BluetoothPanel {} }
        },

        // ---------- Network ----------
        SettingsPage {
            title: "Network"
            icon: "\uf0ac"
            keywords: "internet wifi wi-fi wlan ethernet lan ip vpn netzwerk verbindung"
            group: "Settings"
            content: Component { NetworkPanel {} }
        },

        // ---------- Keybinds ----------
        SettingsPage {
            title: "Keybinds"
            icon: "\uf11c"
            keywords: "shortcuts hotkeys keys keyboard hyprland quickshell tastenkürzel tasten tastatur"
            group: "Settings"
            content: Component { KeybindsPanel {} }
        },

        // ---------- Dashboard ----------
        SettingsPage {
            title: "Dashboard"
            icon: "\uf0e4"
            keywords: "time date world clock calendar notes weather uhr uhrzeit zeit datum kalender notizen wetter"
            sections: ["Clock", "Calendar", "Weather"]
            content: Component { DashboardPanel {} }
        },

        // ---------- Claude ----------
        SettingsPage {
            title: "Claude"
            icon: "\udb81\udea9"
            keywords: "ai usage limits tokens ki nutzung verbrauch"
            content: Component { ClaudePanel {} }
        }
    ]
}

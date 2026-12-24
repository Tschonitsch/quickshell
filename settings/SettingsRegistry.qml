// SettingsRegistry.qml
// List of all pages in the settings window.
//
// Add a page:
//   1. Create panels/MyPanel.qml with a Column as root. The window sets the
//      width, the height comes from implicitHeight. Ready-made building blocks
//      are in controls/ (card, row, switch, stepper, choice, button).
//   2. Add another SettingsPage block below.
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
            group: "Settings"
            content: Component { SystemInfoPanel {} }
        },

        // ---------- Appearance ----------
        SettingsPage {
            title: "Appearance"
            icon: "\uf1fc"
            group: "Settings"
            content: Component { AppearancePanel {} }
        },

        // ---------- Notifications ----------
        SettingsPage {
            title: "Notifications"
            icon: "\uf0f3"
            group: "Settings"
            content: Component { NotificationsPanel {} }
        },

        // ---------- Audio ----------
        SettingsPage {
            title: "Audio"
            icon: "\uf028"
            group: "Settings"
            content: Component { AudioPanel {} }
        },

        // ---------- Bluetooth ----------
        SettingsPage {
            title: "Bluetooth"
            icon: "\uf293"
            group: "Settings"
            content: Component { BluetoothPanel {} }
        },

        // ---------- Network ----------
        SettingsPage {
            title: "Network"
            icon: "\uf0ac"
            group: "Settings"
            content: Component { NetworkPanel {} }
        },

        // ---------- Keybinds ----------
        SettingsPage {
            title: "Keybinds"
            icon: "\uf11c"
            group: "Settings"
            content: Component { KeybindsPanel {} }
        },

        // ---------- Dashboard ----------
        SettingsPage {
            title: "Dashboard"
            icon: "\uf0e4"
            sections: ["Clock", "Calendar", "Weather"]
            content: Component { DashboardPanel {} }
        },

        // ---------- Claude ----------
        SettingsPage {
            title: "Claude"
            icon: "\udb81\udea9"
            content: Component { ClaudePanel {} }
        }
    ]
}

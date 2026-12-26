// SettingsRegistry.qml
// List of all pages in the settings window.
//
// Add a page:
//   1. Create panels/MyPanel.qml with a Column as root. The window sets the
//      width, the height comes from implicitHeight. Ready-made building blocks
//      are in controls/ (card, row, switch, stepper, choice, button).
//   2. Add another SettingsPage block below. The search finds its titles, labels
//      and descriptions by itself, "keywords" are additional words.
// Pages with the same group are listed together below its name, in the order of
// this list. Groups are System, Hardware and Desktop.
// Sidebar entry, heading and scrolling come for free. Values that should be
// saved belong in config/Config.qml.

pragma Singleton

import QtQuick
import Quickshell
import qs.settings.panels

Singleton {
    // ---------- Pages ----------
    readonly property list<SettingsPage> pages: [
        // ---------- System Info ----------
        SettingsPage {
            title: "System Info"
            icon: "\uf05a"
            keywords: "computer hardware cpu gpu memory ram disk kernel uptime os prozessor speicher festplatte bildschirm monitor"
            group: "System"
            content: Component { SystemInfoPanel {} }
        },

        // ---------- Processes ----------
        SettingsPage {
            title: "Processes"
            icon: "\uf0ae"
            keywords: "task manager btop htop top kill close cpu memory ram programs prozesse beenden schließen programme auslastung"
            group: "System"
            content: Component { ProcessesPanel {} }
        },

        // ---------- Services ----------
        SettingsPage {
            title: "Services"
            icon: "\uf085"
            keywords: "systemd systemctl daemon units journal log autostart boot dienste dienst starten stoppen neustarten"
            group: "System"
            content: Component { ServicesPanel {} }
        },

        // ---------- Displays ----------
        SettingsPage {
            title: "Displays"
            icon: "\uf108"
            keywords: "monitor screen brightness dim resolution refresh rate hertz hz scale rotation position hyprland bildschirm helligkeit auflösung drehen skalierung anordnung"
            group: "Hardware"
            content: Component { DisplaysPanel {} }
        },

        // ---------- Appearance ----------
        SettingsPage {
            title: "Appearance"
            icon: "\uf1fc"
            keywords: "theme design look font text dark light mode matugen scheme palette colors farbschema game mode gaming performance animations blur spielmodus spiele animationen aussehen farben schrift hell dunkel ecken"
            group: "Desktop"
            content: Component { AppearancePanel {} }
        },

        // ---------- Night Light ----------
        SettingsPage {
            title: "Night Light"
            icon: "\uf0eb"
            keywords: "blue light filter warm colors temperature schedule eyes nachtlicht blaufilter nachtmodus augen uhrzeit stärke"
            group: "Desktop"
            content: Component { NightLightPanel {} }
        },

        // ---------- Notifications ----------
        SettingsPage {
            title: "Notifications"
            icon: "\uf0f3"
            keywords: "alerts messages popups dnd benachrichtigungen nicht stören"
            group: "Desktop"
            content: Component { NotificationsPanel {} }
        },

        // ---------- Audio ----------
        SettingsPage {
            title: "Audio"
            icon: "\uf028"
            keywords: "sound volume microphone speaker headphones mute lautstärke ton mikrofon kopfhörer lautsprecher programme stumm"
            group: "Hardware"
            keepTabs: true
            content: Component { AudioPanel {} }
        },

        // ---------- Bluetooth ----------
        SettingsPage {
            title: "Bluetooth"
            icon: "\uf293"
            keywords: "wireless devices pair geräte koppeln"
            group: "Hardware"
            content: Component { BluetoothPanel {} }
        },

        // ---------- Battery ----------
        SettingsPage {
            title: "Battery"
            icon: "\udb80\udc79"
            keywords: "charge power akku batterie ladung ladestand laden maus tastatur mouse keyboard laptop"
            group: "Hardware"
            content: Component { BatteryPanel {} }
        },

        // ---------- Network ----------
        SettingsPage {
            title: "Network"
            icon: "\uf0ac"
            keywords: "internet wifi wi-fi wlan ethernet lan ip vpn netzwerk verbindung"
            group: "Hardware"
            content: Component { NetworkPanel {} }
        },

        // ---------- Lock Screen ----------
        SettingsPage {
            title: "Lock Screen"
            icon: "\uf023"
            keywords: "idle timeout password automatic sperren sperrbildschirm sperre automatisch passwort"
            group: "Desktop"
            content: Component { LockPanel {} }
        },

        // ---------- Keybinds ----------
        SettingsPage {
            title: "Keybinds"
            icon: "\uf11c"
            keywords: "shortcuts hotkeys keys keyboard hyprland quickshell tastenkürzel tasten tastatur"
            group: "Desktop"
            content: Component { KeybindsPanel {} }
        },

        // ---------- Dashboard ----------
        SettingsPage {
            title: "Dashboard"
            icon: "\uf0e4"
            keywords: "time date world clock calendar notes weather uhr uhrzeit zeit datum kalender notizen wetter"
            group: "Desktop"
            sections: ["Clock", "Calendar", "Weather"]
            content: Component { DashboardPanel {} }
        },

        // ---------- Claude ----------
        SettingsPage {
            title: "Claude"
            icon: "\udb81\udea9"
            keywords: "ai usage limits tokens extra credit money ki nutzung verbrauch guthaben geld"
            group: "Desktop"
            content: Component { ClaudePanel {} }
        }
    ]
}

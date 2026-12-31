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
// this list. Groups are System, Hardware and Desktop. A page with "parts" shows
// them as tabs, each part is described like a page of its own.
// Sidebar entry, heading and scrolling come for free. Values that should be
// saved belong in config/Config.qml.

// ---------- Imports ----------
pragma Singleton

import QtQuick
import Quickshell
import qs.settings.panels
// ---------- Imports ----------

Singleton {
    // ---------- Pages ----------
    readonly property list<SettingsPage> pages: [
        // ---------- System ----------
        SettingsPage {
            title: "System"
            icon: "\uf2db"
            group: "System"
            subtitle: "Info, processes, services"
            parts: [
                SettingsPage {
                    title: "System Info"
                    icon: "\uf05a"
                    keywords: "computer hardware cpu gpu memory ram disk kernel uptime os prozessor speicher festplatte bildschirm monitor"
                    content: Component { SystemInfoPanel {} }
                },
                SettingsPage {
                    title: "Processes"
                    icon: "\uf0ae"
                    keywords: "task manager btop htop top kill close cpu memory ram programs prozesse beenden schließen programme auslastung"
                    content: Component { ProcessesPanel {} }
                },
                SettingsPage {
                    title: "Services"
                    icon: "\uf085"
                    keywords: "systemd systemctl daemon units journal log autostart boot dienste dienst starten stoppen neustarten"
                    content: Component { ServicesPanel {} }
                }
            ]
        },
        // ---------- System ----------

        // ---------- Packages ----------
        SettingsPage {
            title: "Packages"
            icon: "\uf187"
            group: "System"
            subtitle: "Install, remove"
            parts: [
                SettingsPage {
                    title: "Official Repo"
                    icon: "\uf187"
                    keywords: "pacman install software programs pakete installieren programme"
                    content: Component { PackagesPanel { mode: "repo" } }
                },
                SettingsPage {
                    title: "AUR"
                    icon: "\uf187"
                    keywords: "yay arch user repository install software pakete installieren"
                    content: Component { PackagesPanel { mode: "aur" } }
                },
                SettingsPage {
                    title: "Package Removal"
                    icon: "\uf1f8"
                    keywords: "uninstall remove pacman pakete entfernen deinstallieren löschen"
                    content: Component { PackagesPanel { mode: "remove" } }
                }
            ]
        },
        // ---------- Packages ----------

        // ---------- Usage ----------
        SettingsPage {
            title: "Usage"
            icon: "\uf080"
            group: "System"
            subtitle: "Time, messages, Claude"
            parts: [
                SettingsPage {
                    title: "Screen Time"
                    icon: "\uf017"
                    keywords: "usage programs apps hours week history bildschirmzeit nutzung verbrauch programme stunden woche verlauf"
                    content: Component { ScreenTimePanel {} }
                },
                SettingsPage {
                    title: "Notification Stats"
                    icon: "\uf080"
                    keywords: "statistics count apps programs week history messages benachrichtigungen statistik anzahl programme woche verlauf"
                    content: Component { NotificationStatsPanel {} }
                },
                SettingsPage {
                    title: "Claude"
                    icon: "\udb81\udea9"
                    keywords: "ai usage limits tokens extra credit money ki nutzung verbrauch guthaben geld"
                    content: Component { ClaudePanel {} }
                }
            ]
        },
        // ---------- Usage ----------

        // ---------- Connections ----------
        SettingsPage {
            title: "Connections"
            icon: "\uf0ac"
            group: "Hardware"
            subtitle: "Wi-Fi, VPN, Bluetooth"
            parts: [
                SettingsPage {
                    title: "Network"
                    icon: "\uf0ac"
                    keywords: "internet wifi wi-fi wlan ethernet lan ip vpn netzwerk verbindung"
                    content: Component { NetworkPanel {} }
                },
                SettingsPage {
                    title: "Bluetooth"
                    icon: "\uf293"
                    keywords: "wireless devices pair geräte koppeln"
                    content: Component { BluetoothPanel {} }
                }
            ]
        },
        // ---------- Connections ----------

        // ---------- Displays ----------
        SettingsPage {
            title: "Displays"
            icon: "\uf108"
            group: "Hardware"
            subtitle: "Screens, night light"
            parts: [
                SettingsPage {
                    title: "Displays"
                    icon: "\uf108"
                    keywords: "monitor screen brightness dim resolution refresh rate hertz hz scale rotation position hyprland bildschirm helligkeit auflösung drehen skalierung anordnung"
                    content: Component { DisplaysPanel {} }
                },
                SettingsPage {
                    title: "Night Light"
                    icon: "\uf0eb"
                    keywords: "blue light filter warm colors temperature schedule eyes nachtlicht blaufilter nachtmodus augen uhrzeit stärke"
                    content: Component { NightLightPanel {} }
                }
            ]
        },
        // ---------- Displays ----------

        // ---------- Audio ----------
        SettingsPage {
            title: "Audio"
            icon: "\uf028"
            group: "Hardware"
            subtitle: "Devices, volume"
            keywords: "sound volume microphone speaker headphones mute lautstärke ton mikrofon kopfhörer lautsprecher programme stumm"
            keepTabs: true
            content: Component { AudioPanel {} }
        },
        // ---------- Audio ----------

        // ---------- Battery ----------
        SettingsPage {
            title: "Battery"
            icon: "\udb80\udc79"
            group: "Hardware"
            subtitle: "Charge, warnings"
            keywords: "warning alert low profile brightness warnung warnungen regeln charge power akku batterie ladung ladestand laden maus tastatur mouse keyboard laptop"
            content: Component { BatteryPanel {} }
        },
        // ---------- Battery ----------

        // ---------- Appearance ----------
        SettingsPage {
            title: "Appearance"
            icon: "\uf1fc"
            group: "Desktop"
            subtitle: "Colors, font, corners"
            keywords: "theme design look font text dark light mode matugen scheme palette colors farbschema game mode gaming performance animations blur spielmodus spiele animationen aussehen farben schrift hell dunkel ecken top bar rings numbers percent windows monitors leiste ringe zahlen prozent fenster monitore"
            content: Component { AppearancePanel {} }
        },
        // ---------- Appearance ----------

        // ---------- Dashboard ----------
        SettingsPage {
            title: "Dashboard"
            icon: "\uf0e4"
            group: "Desktop"
            subtitle: "Clock, calendar, weather"
            keywords: "time date world clock calendar notes weather uhr uhrzeit zeit datum kalender notizen wetter"
            sections: ["Clock", "Calendar", "Weather"]
            content: Component { DashboardPanel {} }
        },
        // ---------- Dashboard ----------

        // ---------- Notifications ----------
        SettingsPage {
            title: "Notifications"
            icon: "\uf0f3"
            group: "Desktop"
            subtitle: "Popups, sound, quiet"
            keywords: "alerts messages popups dnd benachrichtigungen nicht stören"
            content: Component { NotificationsPanel {} }
        },
        // ---------- Notifications ----------

        // ---------- Lock Screen ----------
        SettingsPage {
            title: "Lock Screen"
            icon: "\uf023"
            group: "Desktop"
            subtitle: "Automatic lock"
            keywords: "idle timeout password automatic sperren sperrbildschirm sperre automatisch passwort"
            content: Component { LockPanel {} }
        },
        // ---------- Lock Screen ----------

        // ---------- Keybinds ----------
        SettingsPage {
            title: "Keybinds"
            icon: "\uf11c"
            group: "Desktop"
            subtitle: "All shortcuts"
            keywords: "shortcuts hotkeys keys keyboard hyprland quickshell tastenkürzel tasten tastatur"
            content: Component { KeybindsPanel {} }
        }
        // ---------- Keybinds ----------
    ]

    // Every page with content of its own: the parts instead of the page that
    // holds them.
    readonly property var leaves: [...pages].reduce((all, page) => [...all, ...leavesOf(page)], [])

    function leavesOf(page) {
        return page.parts.length > 0 ? [...page.parts] : [page];
    }
    // ---------- Pages ----------
}

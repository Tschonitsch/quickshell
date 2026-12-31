// Config.qml
// User settings, stored in config.json next to shell.qml. Changing a property
// saves it, and external edits to the file are picked up automatically.
//
// Add a setting: declare a property with its default value below, then use it
// anywhere through Config.<section>.<property>.

// ---------- Imports ----------
pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
// ---------- Imports ----------

Singleton {
    // ---------- Properties ----------
    readonly property alias notifications: adapter.notifications
    readonly property alias wallpaper: adapter.wallpaper
    readonly property alias bar: adapter.bar
    readonly property alias displays: adapter.displays
    readonly property alias weather: adapter.weather
    readonly property alias appearance: adapter.appearance
    readonly property alias lock: adapter.lock
    readonly property alias nightLight: adapter.nightLight
    readonly property alias battery: adapter.battery
    readonly property alias sounds: adapter.sounds
    // ---------- Properties ----------

    // ---------- File ----------
    FileView {
        // ---------- Properties ----------
        id: file
        path: Quickshell.shellPath("config.json")
        blockLoading: true
        watchChanges: true
        // ---------- Properties ----------
        // ---------- Handlers ----------
        onFileChanged: reload()
        // Once for all changes made together: written one by one, reloading the
        // first write can undo the second change.
        onAdapterUpdated: Qt.callLater(writeAdapter)
        // First start: create the file with the default values.
        onLoadFailed: error => {
            if (error === FileViewError.FileNotFound)
                writeAdapter();
            else
                console.warn("Config: cannot read config.json: " + FileViewError.toString(error));
        }
        // ---------- Handlers ----------

        // ---------- Adapter ----------
        JsonAdapter {
            // ---------- Properties ----------
            id: adapter
            // ---------- Properties ----------

            // ---------- Appearance ----------
            // Read through Theme.qml, never directly.
            property JsonObject appearance: JsonObject {
                property string font: "JetBrainsMono Nerd Font"
                // Size of normal text in pixels, all others follow it
                property int fontSize: 13
                // "square", "small", "medium" or "round"
                property string corners: "round"
                // Times as 2:05 PM instead of 14:05
                property bool hour12: false
            }
            // ---------- Appearance ----------

            // ---------- Notifications ----------
            property JsonObject notifications: JsonObject {
                property bool doNotDisturb: false
                // When it ends by itself, in ms since 1970. 0 for never.
                property real doNotDisturbUntil: 0
                property int popupSeconds: 5
                // File in notifications/sounds, or empty for no sound
                property string sound: "ocean/message-new-instant.oga"
                property bool soundMuted: false         // keeps the choice
                property int soundVolume: 5             // 1 to 10
                property int maxPopups: 5
                // Design of the clipboard: "focus", "tiles" or "groups"
                property string clipboardDesign: "focus"
                // Monitor name, or empty for the focused monitor
                property string monitor: ""
                // Notifications that are never shown, one rule per entry. "app" is
                // the name of the program. With "text" only those whose title or
                // text starts with it, without it all of the program.
                property var hidden: [
                    // The bar already shows a running recording.
                    { app: "HyprCapture", text: "recording" },
                    { app: "HyprCapture", text: "Merging sound" },
                    { app: "HyprCapture", text: "gpu-screen-recorder" }
                ]
            }
            // ---------- Notifications ----------

            // ---------- Bar ----------
            property JsonObject bar: JsonObject {
                property bool enabled: false
                // Rings around the status icons on the right
                property bool rings: true
                // The state of these icons also as a number next to them
                property bool numbers: false
                // The list below the program name shows the windows of all
                // monitors, not only those of its own
                property bool allWindows: false
                // How the panels below the bar open: "slide", "genie", "drop",
                // "rubber", "capsule", "blocks" or "ink"
                property string animation: "slide"
                // How fast they run: 1 is normal, 2 takes half the time
                property real animationSpeed: 1
                // Tab of the dashboard that was open last
                property string dashboardTab: "GitHub"
                // The same for the quick menu
                property string quickTab: "Controls"
                // Order of its tiles, changed by dragging them
                property list<string> quickTiles: ["wifi", "bluetooth", "microphone",
                    "darkMode", "nightLight", "statusBar", "doNotDisturb", "gameMode",
                    "wallpaper", "settings"]
            }
            // ---------- Bar ----------

            // ---------- Displays ----------
            property JsonObject displays: JsonObject {
                // Names of the monitors with nothing but the frame, see Screens.qml
                property list<string> off: []
            }
            // ---------- Displays ----------

            // ---------- Wallpaper ----------
            property JsonObject wallpaper: JsonObject {
                property string folder: "~/Pictures/Wallpapers"
                // Matugen scheme type, see "matugen image --help"
                property string scheme: "scheme-neutral"
                // "dark" or "light"
                property string mode: "dark"
                // Paths relative to the folder above
                property list<string> favorites: []
            }
            // ---------- Wallpaper ----------

            // ---------- Lock Screen ----------
            property JsonObject lock: JsonObject {
                // Without input until the screen locks, 0 for never
                property int minutes: 0
                // Not while a program keeps the screen awake
                property bool waitForVideos: true
            }
            // ---------- Lock Screen ----------

            // ---------- Night Light ----------
            property JsonObject battery: JsonObject {
                // Warnings, see BatteryGuard.qml. Always saved as a whole.
                property var rules: []
            }

            property JsonObject nightLight: JsonObject {
                property bool scheduled: false
                // Minutes since midnight
                property int from: 1260             // 21:00
                property int to: 420                // 07:00
                property int strength: 55           // 0 to 100
                // Set by the button: -1 follows the times, 0 off, 1 on. It holds
                // until the times would switch anyway.
                property int forced: -1
                property bool forcedInTimes: false
            }
            // ---------- Night Light ----------

            // ---------- Sounds ----------
            property JsonObject sounds: JsonObject {
                // Volume from 0 to 100 per sound, 60 if not set
                property var volumes: ({})
            }
            // ---------- Sounds ----------

            // ---------- Weather ----------
            property JsonObject weather: JsonObject {
                // { name, latitude, longitude }, or null to estimate it from the
                // public IP address. One value, so it is always saved as a whole.
                property var place: null
            }
            // ---------- Weather ----------
        }
        // ---------- Adapter ----------
    }
    // ---------- File ----------
}

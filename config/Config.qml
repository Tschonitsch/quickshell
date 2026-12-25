// Config.qml
// User settings, stored in config.json next to shell.qml. Changing a property
// saves it, and external edits to the file are picked up automatically.
//
// Add a setting: declare a property with its default value below, then use it
// anywhere through Config.<section>.<property>.

pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    readonly property alias notifications: adapter.notifications
    readonly property alias wallpaper: adapter.wallpaper
    readonly property alias bar: adapter.bar
    readonly property alias weather: adapter.weather
    readonly property alias appearance: adapter.appearance
    readonly property alias lock: adapter.lock

    FileView {
        id: file
        path: Quickshell.shellPath("config.json")
        blockLoading: true
        watchChanges: true
        onFileChanged: reload()
        onAdapterUpdated: writeAdapter()
        // First start: create the file with the default values.
        onLoadFailed: error => {
            if (error === FileViewError.FileNotFound)
                writeAdapter();
            else
                console.warn("Config: cannot read config.json: " + FileViewError.toString(error));
        }

        JsonAdapter {
            id: adapter

            // ---------- Appearance ----------
            // Read through Theme.qml, never directly.
            property JsonObject appearance: JsonObject {
                property string font: "JetBrainsMono Nerd Font"
                // Size of normal text in pixels, all others follow it
                property int fontSize: 13
                // "square", "small", "medium" or "round"
                property string corners: "round"
            }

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
                // Monitor name, or empty for the focused monitor
                property string monitor: ""
            }

            // ---------- Bar ----------
            property JsonObject bar: JsonObject {
                property bool enabled: false
                // Tab of the dashboard that was open last
                property string dashboardTab: "Screen time"
                // The same for the quick menu
                property string quickTab: "Controls"
            }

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

            // ---------- Lock Screen ----------
            property JsonObject lock: JsonObject {
                // Without input until the screen locks, 0 for never
                property int minutes: 0
                // Not while a program keeps the screen awake
                property bool waitForVideos: true
            }

            // ---------- Weather ----------
            property JsonObject weather: JsonObject {
                // { name, latitude, longitude }, or null to estimate it from the
                // public IP address. One value, so it is always saved as a whole.
                property var place: null
            }
        }
    }
}

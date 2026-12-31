// LockInfo.qml
// Everything the lock screen shows next to the login, once for all monitors.

// ---------- Imports ----------
import QtQuick
import Quickshell
import Quickshell.Io
import qs.bar
import qs.settings.panels
// ---------- Imports ----------

Scope {
    // ---------- Properties ----------
    id: info
    readonly property var load: system
    readonly property var player: current.player

    SystemLoad { id: system }
    CurrentPlayer { id: current }
    // ---------- Properties ----------

    // ---------- Weather ----------
    // Asks the service at most every 15 minutes, see WeatherStore.qml.
    Timer {
        interval: 60 * 1000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: WeatherStore.refresh()
    }
    // ---------- Weather ----------

    // ---------- Wallpaper and Picture ----------
    // All monitors show the same wallpaper, the first counts.
    property string wallpaper: ""
    property string face: ""            // ~/.face, if there is one

    function fileUrl(path) {
        return path ? "file://" + path.split("/").map(encodeURIComponent).join("/") : "";
    }

    Process {
        running: true
        command: ["awww", "query"]
        stdout: StdioCollector {
            onStreamFinished: info.wallpaper = info.fileUrl(text.match(/displaying: image: (.+)/)?.[1] ?? "")
        }
    }

    Process {
        running: true
        command: ["sh", "-c", '[ -r "$HOME/.face" ] && printf %s "$HOME/.face"']
        stdout: StdioCollector {
            onStreamFinished: info.face = info.fileUrl(text)
        }
    }
    // ---------- Wallpaper and Picture ----------

    // ---------- Notifications ----------
    // Only the shell receives them, so it is asked. It sends app names and
    // numbers, never what is written in them.
    property var apps: []               // [{ name, count }], newest first

    Process {
        id: question
        command: ["quickshell", "ipc", "--path", Quickshell.shellPath("shell.qml"),
            "call", "notifications", "apps"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    info.apps = JSON.parse(text);
                } catch (problem) {
                    info.apps = [];     // the shell is not running
                }
            }
        }
    }

    Timer {
        interval: 5000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: question.running = true
    }
    // ---------- Notifications ----------
}

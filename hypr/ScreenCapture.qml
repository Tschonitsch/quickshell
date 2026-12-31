// ScreenCapture.qml
// Screenshots and recordings with the Hyprland plugin HyprCapture, and picking a
// color with hyprpicker. Also knows about recordings started with a key, see
// recording.py.

// ---------- Imports ----------
pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
// ---------- Imports ----------

Singleton {
    // ---------- Properties ----------
    id: capture
    // ---------- Properties ----------

    // ---------- State ----------
    property bool video: false              // what the tools take next
    property bool recording: false
    property int seconds: 0                 // length of the running recording
    property bool canPick: false            // hyprpicker is installed
    readonly property string elapsed: {
        const two = number => String(number).padStart(2, "0");
        const hours = Math.floor(seconds / 3600);
        return (hours > 0 ? hours + ":" : "") + two(Math.floor(seconds / 60) % 60) + ":" + two(seconds % 60);
    }
    // ---------- State ----------

    // ---------- Actions ----------
    // Mode is "region", "window" or "fullscreen".
    function take(mode) {
        later(["hyprctl", "eval", `hl.plugin.hyprcapture.${video && !recording ? "record" : "open"}("${mode}")`]);
    }

    function stop() {
        Quickshell.execDetached(["hyprctl", "eval", "hl.plugin.hyprcapture.record_stop()"]);
    }

    function pick() {
        later(["sh", "-c", "color=$(hyprpicker -a) && [ -n \"$color\" ] && notify-send -e 'Color copied' \"$color\""]);
    }

    // Waits until the panel of the bar has closed, it must not be in the picture.
    property var waiting: []

    function later(command) {
        waiting = command;
        delay.restart();
    }

    Timer {
        id: delay
        interval: 400
        onTriggered: Quickshell.execDetached(capture.waiting)
    }
    // ---------- Actions ----------

    // ---------- Color Picker ----------
    function lookForPicker() {
        finder.running = true;
    }

    Process {
        id: finder
        running: true
        command: ["sh", "-c", "command -v hyprpicker"]
        onExited: code => capture.canPick = code === 0
    }
    // ---------- Color Picker ----------

    // ---------- Recording ----------
    Process {
        running: true
        command: ["python3", Quickshell.shellPath("hypr/recording.py")]
        stdout: SplitParser {
            onRead: line => {
                const now = parseInt(line);
                capture.recording = now >= 0;
                capture.seconds = Math.max(0, now);
            }
        }
    }
    // ---------- Recording ----------
}

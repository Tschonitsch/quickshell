// DeviceUse.qml
// Which of microphone, camera and screen some program is using right now. The
// bar shows it in the group of the clock.

// ---------- Imports ----------
pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Pipewire
import qs.hypr
// ---------- Imports ----------

Singleton {
    // ---------- Properties ----------
    id: use

    readonly property var links: Pipewire.linkGroups.values

    // Recordings from a microphone. Not those of what the speakers play, as
    // music visualizers do, and not level meters.
    readonly property var listeners: links.filter(link => link.target.type === PwNodeType.AudioInStream
        && !link.source.isSink && !link.source.isStream)
    readonly property bool microphone: listeners.some(link =>
        link.target.properties["stream.monitor"] !== "true"
        && link.target.properties["node.passive"] !== "true")

    // Video in PipeWire is either a shared screen or a camera.
    readonly property var videos: links.filter(link => link.source.type === PwNodeType.VideoSource)
    // ---------- Properties ----------
    // ---------- Is Screen ----------
    function isScreen(node) {
        return /^(xdph|xdg-desktop-portal)/.test(node.name);
    }
    // ---------- Is Screen ----------

    // ---------- Properties ----------
    property bool cameraOpen: false         // past PipeWire, see camera.py
    readonly property bool camera: cameraOpen || videos.some(link => !isScreen(link.source))
    readonly property bool screen: ScreenCapture.recording || videos.some(link => isScreen(link.source))
    // ---------- Properties ----------

    // ---------- Pw Object Tracker ----------
    // The properties of a node are only known while it is tracked.
    PwObjectTracker {
        objects: use.listeners.map(link => link.target)
    }
    // ---------- Pw Object Tracker ----------

    // ---------- Camera Watcher ----------
    Process {
        running: true
        command: ["python3", Quickshell.shellPath("hypr/camera.py")]
        stdout: SplitParser {
            onRead: line => use.cameraOpen = line === "1"
        }
    }
    // ---------- Camera Watcher ----------
}

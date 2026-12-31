// SystemLoad.qml
// Load of processor, graphics card and memory with the last values of each. One
// instance is enough for the bars of all monitors.

// ---------- Imports ----------
import QtQuick
import Quickshell
import qs.settings.panels
// ---------- Imports ----------

Scope {
    // ---------- Properties ----------
    id: root
    readonly property int historyLength: 40
    readonly property alias stats: stats
    // ---------- Properties ----------

    // ---------- Values ----------
    // 0 to 1, or -1 until known
    readonly property real cpu: stats.cpuUsage
    readonly property real gpu: stats.gpuUsage
    readonly property real memory: stats.memoryTotal > 0 ? stats.memoryUsed / stats.memoryTotal : -1

    // Kind -> last values, newest at the end
    property var history: ({ cpu: [], gpu: [], memory: [] })

    function extended(kind) {
        return history[kind].concat(Math.max(0, root[kind])).slice(-historyLength);
    }

    SystemStats {
        id: stats
        interval: 2000
        onUpdated: root.history = {
            cpu: root.extended("cpu"),
            gpu: root.extended("gpu"),
            memory: root.extended("memory")
        }
    }
    // ---------- Values ----------
}

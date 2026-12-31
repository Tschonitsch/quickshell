// SystemStats.qml
// Live usage values, read directly from /proc and /sys without starting any
// programs. Only runs while an instance exists. Values are -1 until known.

// ---------- Imports ----------
import QtQuick
import Quickshell
import Quickshell.Io
// ---------- Imports ----------

Scope {
    // ---------- Properties ----------
    id: root

    property int interval: 1000         // ms between two readings
    signal updated()
    // ---------- Properties ----------

    // ---------- Values ----------
    property real cpuUsage: -1          // 0 to 1
    property real gpuUsage: -1          // 0 to 1
    property real cpuTemperature: -1    // °C
    property real gpuTemperature: -1    // °C
    property real memoryUsed: -1        // bytes
    property real memoryTotal: -1
    property real vramUsed: -1
    property real vramTotal: -1
    // ---------- Values ----------

    // ---------- Sensor Files ----------
    property string gpuFolder: ""
    property string gpuTemperatureFile: ""
    property string cpuTemperatureFile: ""

    // Card and hwmon numbers can change on every boot, so look them up once.
    // The card with the most memory is the dedicated one.
    Process {
        running: true
        command: ["sh", "-c", `
            for device in /sys/class/drm/card[0-9]/device; do
                [ -r "$device/gpu_busy_percent" ] || continue
                for sensor in "$device"/hwmon/hwmon*/temp1_input; do break; done
                echo "gpu $(cat "$device/mem_info_vram_total") $device $sensor"
            done
            for monitor in /sys/class/hwmon/hwmon*; do
                case "$(cat "$monitor/name")" in
                    k10temp|coretemp) echo "cpu 0 $monitor/temp1_input" ;;
                esac
            done`]
        stdout: StdioCollector {
            onStreamFinished: {
                let mostMemory = -1;
                for (const line of text.trim().split("\n")) {
                    const [kind, memory, path, sensor] = line.split(" ");
                    if (kind === "cpu") {
                        root.cpuTemperatureFile = path;
                    } else if (kind === "gpu" && Number(memory) > mostMemory) {
                        mostMemory = Number(memory);
                        root.gpuFolder = path;
                        root.gpuTemperatureFile = sensor ?? "";
                    }
                }
                root.update();
            }
        }
    }
    // ---------- Sensor Files ----------

    // ---------- Files ----------
    StatFile { id: cpuFile; path: "/proc/stat" }
    StatFile { id: memoryFile; path: "/proc/meminfo" }
    StatFile { id: cpuTemperatureView; path: root.cpuTemperatureFile }
    StatFile { id: gpuTemperatureView; path: root.gpuTemperatureFile }
    StatFile { id: gpuUsageView; path: root.gpuFolder ? root.gpuFolder + "/gpu_busy_percent" : "" }
    StatFile { id: vramUsedView; path: root.gpuFolder ? root.gpuFolder + "/mem_info_vram_used" : "" }
    StatFile { id: vramTotalView; path: root.gpuFolder ? root.gpuFolder + "/mem_info_vram_total" : "" }
    // ---------- Files ----------

    // ---------- CPU ----------
    // /proc/stat counts time since boot, so usage is the change between reads.
    property real lastTotal: -1
    property real lastIdle: 0

    function updateCpu() {
        // user nice system idle iowait irq softirq steal
        const times = cpuFile.read().split("\n")[0].split(/\s+/).slice(1, 9).map(Number);
        if (times.length < 8)
            return;
        const total = times.reduce((sum, time) => sum + time, 0);
        const idle = times[3] + times[4];
        if (root.lastTotal >= 0 && total > root.lastTotal)
            root.cpuUsage = 1 - (idle - root.lastIdle) / (total - root.lastTotal);
        root.lastTotal = total;
        root.lastIdle = idle;
    }
    // ---------- CPU ----------

    // ---------- Memory ----------
    function updateMemory() {
        const content = memoryFile.read();
        const total = content.match(/MemTotal:\s+(\d+)/);
        const available = content.match(/MemAvailable:\s+(\d+)/);
        if (!total || !available)
            return;
        root.memoryTotal = Number(total[1]) * 1024;
        root.memoryUsed = root.memoryTotal - Number(available[1]) * 1024;
    }
    // ---------- Memory ----------

    // ---------- Update ----------
    function update() {
        root.updateCpu();
        root.updateMemory();
        const busy = gpuUsageView.number();
        root.gpuUsage = busy < 0 ? -1 : busy / 100;
        root.vramUsed = vramUsedView.number();
        root.vramTotal = vramTotalView.number();
        const cpuHeat = cpuTemperatureView.number();
        root.cpuTemperature = cpuHeat < 0 ? -1 : cpuHeat / 1000;
        const gpuHeat = gpuTemperatureView.number();
        root.gpuTemperature = gpuHeat < 0 ? -1 : gpuHeat / 1000;
        root.updated();
    }

    Timer {
        interval: root.interval
        running: true
        repeat: true
        onTriggered: root.update()
    }
    // ---------- Update ----------
}

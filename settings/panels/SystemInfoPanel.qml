// SystemInfoPanel.qml
// Live usage (SystemStats), monitors, and system information
// from fastfetch. Serial numbers, IP addresses and the like are not shown.

// ---------- Imports ----------
import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import qs
import qs.settings.controls
import qs.settings.panels
// ---------- Imports ----------

Column {
    // ---------- Properties ----------
    id: panel
    spacing: 12

    // [{ title, rows: [{ label, value, fraction? }] }]
    property var groups: []
    property string message: "Loading system information …"
    // ---------- Properties ----------

    // ---------- Formatting ----------
    function formatUptime(milliseconds) {
        const minutes = Math.floor(milliseconds / 60000);
        const days = Math.floor(minutes / 1440);
        const hours = Math.floor(minutes % 1440 / 60);
        return (days > 0 ? days + " d " : "") + hours + " h " + minutes % 60 + " min";
    }

    function usageRow(label, used, total, suffix) {
        const fraction = total > 0 ? used / total : 0;
        return {
            icon: "\udb80\udeca",
            label: label,
            value: Format.bytes(used) + " / " + Format.bytes(total)
                + " (" + Math.round(fraction * 100) + "%)" + (suffix ?? ""),
            fraction: fraction
        };
    }

    // "12% · 49 °C", without the parts that are not known
    function formatLoad(usage, temperature) {
        return [
            usage >= 0 ? Math.round(usage * 100) + "%" : "–",
            temperature >= 0 ? Math.round(temperature) + " °C" : ""
        ].filter(part => part !== "").join(" · ");
    }
    // ---------- Formatting ----------

    // ---------- Prepare fastfetch Data ----------
    function buildGroups(modules) {
        const data = {};
        for (const module of modules) {
            if (module.result !== undefined && module.result !== null)
                data[module.type] = module.result;
        }

        const system = [];
        const hardware = [];
        const storage = [];

        if (data.OS)
            system.push({ icon: "\udb80\udf3d", label: "OS", value: data.OS.prettyName });
        if (data.Kernel)
            system.push({ icon: "\udb82\udcbb", label: "Kernel", value: data.Kernel.name + " " + data.Kernel.release });
        if (data.WM)
            system.push({ icon: "\udb81\uddb2", label: "Window manager", value: data.WM.prettyName + " "
                + data.WM.version + " (" + data.WM.protocolName + ")" });
        // fastfetch would only see its parent process, so use the environment.
        const shell = Quickshell.env("SHELL");
        if (shell)
            system.push({ icon: "\udb80\udd8d", label: "Shell", value: shell.split("/").pop() });
        if (data.Packages)
            system.push({ icon: "\udb80\udfd7", label: "Packages", value: String(data.Packages.all) });
        if (data.Uptime)
            system.push({ icon: "\udb80\udd50", label: "Uptime", value: formatUptime(data.Uptime.uptime) });

        if (data.CPU)
            hardware.push({ icon: "\udb83\udee0", label: "CPU", value: data.CPU.cpu + " ("
                + data.CPU.cores.logical + " Threads)" });
        for (const gpu of data.GPU ?? [])
            hardware.push({ icon: "\udb82\udcae", label: gpu.type === "Integrated" ? "GPU (integrated)" : "GPU",
                value: gpu.name });

        for (const swap of data.Swap ?? [])
            storage.push(usageRow("Swap", swap.used, swap.total));
        for (const disk of data.Disk ?? []) {
            // Btrfs subvolumes would list the same drive again.
            if (!disk.volumeType.includes("Regular") && !disk.volumeType.includes("External"))
                continue;
            storage.push(usageRow(disk.mountpoint, disk.bytes.total - disk.bytes.free,
                disk.bytes.total, " · " + disk.filesystem));
        }

        return [
            { icon: "\udb80\udf22", title: "System", rows: system },
            { icon: "\udb81\ude1a", title: "Hardware", rows: hardware },
            { icon: "\udb80\udeca", title: "Storage", rows: storage }
        ].filter(group => group.rows.length > 0);
    }
    // ---------- Prepare fastfetch Data ----------

    // ---------- Run fastfetch ----------
    Process {
        id: fetcher
        running: true
        command: ["fastfetch", "--config", "none", "--format", "json", "-s",
                  "os:kernel:uptime:packages:wm:cpu:gpu:swap:disk"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    panel.groups = panel.buildGroups(JSON.parse(text));
                } catch (error) {
                    console.warn("System info: cannot parse fastfetch output: " + error);
                }
            }
        }
        onRunningChanged: {
            if (!running && panel.groups.length === 0)
                panel.message = "No data received. Is fastfetch installed?";
        }
    }

    // These values hardly change, once a minute is enough for uptime and disks.
    // The page only exists while the window is open, so nothing runs afterwards.
    Timer {
        interval: 60000
        running: true
        repeat: true
        onTriggered: fetcher.running = true
    }
    // ---------- Run fastfetch ----------

    // ---------- Usage ----------
    SystemStats {
        id: stats
    }

    SettingsCard {
        icon: "\udb80\udd2a"
        title: "Usage"

        SettingsInfoRow {
            icon: "\udb83\udee0"
            label: "CPU"
            value: panel.formatLoad(stats.cpuUsage, stats.cpuTemperature)
            fraction: Math.max(0, stats.cpuUsage)
        }

        SettingsInfoRow {
            visible: stats.gpuUsage >= 0
            icon: "\udb82\udcae"
            label: "GPU"
            value: panel.formatLoad(stats.gpuUsage, stats.gpuTemperature)
            fraction: Math.max(0, stats.gpuUsage)
        }

        SettingsInfoRow {
            readonly property var usage: panel.usageRow("", stats.memoryUsed, stats.memoryTotal)
            visible: stats.memoryTotal > 0
            icon: "\udb80\udf5b"
            label: "Memory"
            value: usage.value
            fraction: usage.fraction
        }

        SettingsInfoRow {
            readonly property var usage: panel.usageRow("", stats.vramUsed, stats.vramTotal)
            visible: stats.vramTotal > 0
            icon: "\udb83\udfb2"
            label: "Video memory"
            value: usage.value
            fraction: usage.fraction
        }
    }
    // ---------- Usage ----------

    // ---------- Monitors ----------
    SettingsCard {
        icon: "\udb80\udf79"
        title: "Monitors"

        Repeater {
            model: Quickshell.screens

            SettingsInfoRow {
                required property var modelData
                readonly property real refreshRate:
                    Hyprland.monitorFor(modelData)?.lastIpcObject?.refreshRate ?? 0
                icon: "\udb80\udf79"
                label: modelData.name
                value: [modelData.model, modelData.width + " × " + modelData.height,
                    refreshRate > 0 ? Math.round(refreshRate) + " Hz" : ""]
                    .filter(part => part !== "").join(", ")
            }
        }
    }
    // ---------- Monitors ----------

    // ---------- Message without Data ----------
    Text {
        visible: panel.groups.length === 0
        leftPadding: 8
        text: panel.message
        color: Theme.textMuted
        font.family: Theme.fontMono
        font.pixelSize: Theme.fontSizeNormal
    }
    // ---------- Message without Data ----------

    // ---------- Cards ----------
    Repeater {
        model: panel.groups

        SettingsCard {
            id: card
            required property var modelData
            icon: modelData.icon
            title: modelData.title

            Repeater {
                model: card.modelData.rows

                SettingsInfoRow {
                    required property var modelData
                    icon: modelData.icon
                    label: modelData.label
                    value: modelData.value
                    fraction: modelData.fraction ?? -1
                }
            }
        }
    }
    // ---------- Cards ----------
}

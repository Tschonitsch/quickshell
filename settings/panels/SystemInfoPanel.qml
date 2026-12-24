// SystemInfoPanel.qml
// Live usage (SystemStats), monitors with brightness, and system information
// from fastfetch. Serial numbers, IP addresses and the like are not shown.

import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import qs
import qs.brightness
import qs.settings.controls
import qs.settings.panels

Column {
    id: panel
    spacing: 12

    // [{ title, rows: [{ label, value, fraction? }] }]
    property var groups: []
    property string message: "Loading system information …"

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
            system.push({ label: "OS", value: data.OS.prettyName });
        if (data.Kernel)
            system.push({ label: "Kernel", value: data.Kernel.name + " " + data.Kernel.release });
        if (data.WM)
            system.push({ label: "Window manager", value: data.WM.prettyName + " "
                + data.WM.version + " (" + data.WM.protocolName + ")" });
        // fastfetch would only see its parent process, so use the environment.
        const shell = Quickshell.env("SHELL");
        if (shell)
            system.push({ label: "Shell", value: shell.split("/").pop() });
        if (data.Packages)
            system.push({ label: "Packages", value: String(data.Packages.all) });
        if (data.Uptime)
            system.push({ label: "Uptime", value: formatUptime(data.Uptime.uptime) });

        if (data.CPU)
            hardware.push({ label: "CPU", value: data.CPU.cpu + " ("
                + data.CPU.cores.logical + " Threads)" });
        for (const gpu of data.GPU ?? [])
            hardware.push({ label: gpu.type === "Integrated" ? "GPU (integrated)" : "GPU",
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
            { title: "System", rows: system },
            { title: "Hardware", rows: hardware },
            { title: "Storage", rows: storage }
        ].filter(group => group.rows.length > 0);
    }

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

    // ---------- Usage ----------
    SystemStats {
        id: stats
    }

    SettingsCard {
        title: "Usage"

        SettingsInfoRow {
            label: "CPU"
            value: panel.formatLoad(stats.cpuUsage, stats.cpuTemperature)
            fraction: Math.max(0, stats.cpuUsage)
        }

        SettingsInfoRow {
            visible: stats.gpuUsage >= 0
            label: "GPU"
            value: panel.formatLoad(stats.gpuUsage, stats.gpuTemperature)
            fraction: Math.max(0, stats.gpuUsage)
        }

        SettingsInfoRow {
            readonly property var usage: panel.usageRow("", stats.memoryUsed, stats.memoryTotal)
            visible: stats.memoryTotal > 0
            label: "Memory"
            value: usage.value
            fraction: usage.fraction
        }

        SettingsInfoRow {
            readonly property var usage: panel.usageRow("", stats.vramUsed, stats.vramTotal)
            visible: stats.vramTotal > 0
            label: "Video memory"
            value: usage.value
            fraction: usage.fraction
        }
    }

    // ---------- Monitors ----------
    SettingsCard {
        title: "Monitors"

        Repeater {
            model: Quickshell.screens

            // Details on the left, brightness on the right. In a narrow window the
            // brightness moves below.
            Item {
                id: monitor
                required property var modelData
                readonly property var display: BrightnessService.displayFor(modelData.name)
                readonly property real refreshRate:
                    Hyprland.monitorFor(modelData)?.lastIpcObject?.refreshRate ?? 0
                width: parent ? parent.width : 0
                readonly property bool narrow: width < 700
                implicitHeight: brightness.visible ? brightness.y + brightness.height : details.height

                // Read again in case it was changed on the monitor itself.
                Component.onCompleted: {
                    if (display)
                        display.refresh();
                }

                SettingsInfoRow {
                    id: details
                    y: brightness.visible && !monitor.narrow ? (brightness.height - height) / 2 : 0
                    width: brightness.visible && !monitor.narrow ? 440 : parent.width
                    label: monitor.modelData.name
                    value: [monitor.modelData.model,
                        monitor.modelData.width + " × " + monitor.modelData.height,
                        monitor.refreshRate > 0 ? Math.round(monitor.refreshRate) + " Hz" : ""]
                        .filter(part => part !== "").join(", ")
                }

                SettingsSlider {
                    id: brightness
                    x: monitor.narrow ? 0 : details.width + 16
                    y: monitor.narrow ? details.height + 6 : 0
                    width: parent.width - x
                    visible: monitor.display !== null && monitor.display.bus !== ""
                    value: monitor.display ? monitor.display.percent : -1
                    onMoved: value => monitor.display.setPercent(value)

                    BrightnessIcon {
                        anchors.centerIn: parent
                        percent: monitor.display ? monitor.display.percent : 0
                    }
                }
            }
        }
    }

    // ---------- Message without Data ----------
    Text {
        visible: panel.groups.length === 0
        leftPadding: 8
        text: panel.message
        color: Theme.textMuted
        font.family: Theme.fontMono
        font.pixelSize: Theme.fontSizeNormal
    }

    // ---------- Cards ----------
    Repeater {
        model: panel.groups

        SettingsCard {
            id: card
            required property var modelData
            title: modelData.title

            Repeater {
                model: card.modelData.rows

                SettingsInfoRow {
                    required property var modelData
                    label: modelData.label
                    value: modelData.value
                    fraction: modelData.fraction ?? -1
                }
            }
        }
    }
}

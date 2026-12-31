// LoadPopout.qml
// Details about the load of processor, graphics card or memory: the last
// minute, its values and the programs that need the most.

// ---------- Imports ----------
import QtQuick
import qs
import qs.bar
import qs.bar.popouts
import qs.settings.controls
import qs.settings.panels
// ---------- Imports ----------

PopoutPage {
    // ---------- Properties ----------
    id: page
    property var load: null             // SystemLoad
    property string kind
    readonly property var stats: load?.stats ?? null
    readonly property bool isMemory: kind === "memory"
    readonly property bool hasProcesses: kind !== "gpu"

    title: ({ cpu: "Processor", gpu: "Graphics card", memory: "Memory" })[kind] ?? ""
    // ---------- Properties ----------

    // ---------- Formatting ----------
    function percent(fraction) {
        return fraction >= 0 ? Math.round(fraction * 100) + "%" : "";
    }

    function degrees(temperature) {
        return temperature >= 0 ? Math.round(temperature) + " °C" : "";
    }

    // "5.8 of 30.5 GiB"
    function amount(used, total) {
        const unit = 1024 ** 3;
        return total > 0 ? (used / unit).toFixed(1) + " of " + (total / unit).toFixed(1) + " GiB" : "";
    }
    // ---------- Formatting ----------

    // ---------- Last Minute ----------
    SettingsGraph {
        height: 44
        slots: 30
        spacing: 3
        values: page.load?.history[page.kind] ?? []
    }
    // ---------- Last Minute ----------

    // ---------- Values ----------
    PopoutRow {
        label: "Usage"
        value: page.percent(page.load?.[page.kind] ?? -1)
    }

    PopoutRow {
        label: "Temperature"
        value: !page.stats || page.isMemory ? "" : page.degrees(page.kind === "cpu"
            ? page.stats.cpuTemperature : page.stats.gpuTemperature)
    }

    PopoutRow {
        label: "Used"
        value: page.stats && page.isMemory ? page.amount(page.stats.memoryUsed, page.stats.memoryTotal) : ""
    }

    PopoutRow {
        label: "Available"
        value: page.stats && page.isMemory && page.stats.memoryTotal > 0
            ? Format.bytes(page.stats.memoryTotal - page.stats.memoryUsed) : ""
    }

    PopoutRow {
        label: "Video memory"
        value: page.stats && page.kind === "gpu" ? page.amount(page.stats.vramUsed, page.stats.vramTotal) : ""
    }
    // ---------- Values ----------

    // ---------- Programs ----------
    Loader {
        active: page.hasProcesses
        visible: active
        width: parent.width

        sourceComponent: Column {
            id: programs
            readonly property int count: 5
            // The first values for the processor only come with the second reading.
            readonly property bool ready: list.processes.length > 0
                && (page.isMemory || list.processes.some(entry => entry.cpu > 0))
            readonly property var largest: !ready ? [] : [...list.processes]
                .sort((a, b) => page.isMemory ? b.memory - a.memory : b.cpu - a.cpu)
                .slice(0, count)
            spacing: 8

            ProcessStats {
                id: list
            }

            Rectangle {
                width: parent.width
                height: 1
                color: Theme.border
            }

            BarText {
                text: "Top processes"
            }

            // Always the same number of rows, so the panel does not jump.
            Repeater {
                model: programs.count

                PopoutRow {
                    required property int index
                    readonly property var entry: programs.largest[index] ?? null
                    label: entry?.name ?? "…"
                    value: !entry ? "–" : page.isMemory ? Format.bytes(entry.memory)
                        : (entry.cpu * 100).toFixed(1) + "%"
                }
            }
        }
    }
    // ---------- Programs ----------
}

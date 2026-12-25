// DashboardPerformance.qml
// Load of processor, graphics card and memory in large rings, like the small
// ones in the bar, and the programs that keep the processor busy.

import QtQuick
import qs
import qs.bar
import qs.bar.popouts
import qs.settings.controls
import qs.settings.panels

Item {
    id: performance
    signal pageRequested(string page)     // title of a settings page
    readonly property int spacing: 12

    // ---------- Data ----------
    SystemStats {
        id: stats
    }

    ProcessStats {
        id: list
    }

    // The three busiest programs. Processes with the same name count as one.
    readonly property var busiest: {
        const programs = new Map();
        for (const process of list.processes)
            programs.set(process.name, (programs.get(process.name) ?? 0) + process.cpu);
        return [...programs].map(([name, cpu]) => ({ name: name, cpu: cpu }))
            .sort((a, b) => b.cpu - a.cpu).slice(0, 3);
    }

    function degrees(temperature) {
        return temperature >= 0 ? Math.round(temperature) + " °C" : "";
    }

    function share(used, total) {
        return total > 0 ? used / total : -1;
    }

    // "5.8 of 30.5 GiB"
    function amount(used, total) {
        const unit = 1024 ** 3;
        return total > 0 ? (used / unit).toFixed(1) + " of " + (total / unit).toFixed(1) + " GiB" : "";
    }

    // ---------- Load ----------
    DashboardCard {
        id: loadCard
        onClicked: performance.pageRequested("System Info")
        anchors {
            left: parent.left
            right: parent.right
            top: parent.top
            bottom: busyCard.top
            bottomMargin: performance.spacing
        }

        Row {
            id: meters
            readonly property real cellWidth: width / 4
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width

            LoadMeter {
                width: meters.cellWidth
                icon: "\uf4bc"
                label: "CPU"
                fraction: stats.cpuUsage
                note: performance.degrees(stats.cpuTemperature)
            }

            LoadMeter {
                width: meters.cellWidth
                icon: "\udb82\udcae"
                label: "GPU"
                fraction: stats.gpuUsage
                note: performance.degrees(stats.gpuTemperature)
            }

            LoadMeter {
                width: meters.cellWidth
                icon: "\uefc5"
                label: "Memory"
                fraction: performance.share(stats.memoryUsed, stats.memoryTotal)
                note: performance.amount(stats.memoryUsed, stats.memoryTotal)
            }

            LoadMeter {
                width: meters.cellWidth
                icon: "\uf03e"
                label: "Video memory"
                fraction: performance.share(stats.vramUsed, stats.vramTotal)
                note: performance.amount(stats.vramUsed, stats.vramTotal)
            }
        }
    }

    // ---------- Busiest Programs ----------
    DashboardCard {
        id: busyCard
        onClicked: performance.pageRequested("Processes")
        anchors {
            left: parent.left
            right: parent.right
            bottom: parent.bottom
        }
        height: 60
        padding: 20

        SettingsText {
            id: busyTitle
            anchors.verticalCenter: parent.verticalCenter
            text: "Busiest"
            color: Theme.textMuted
        }

        Row {
            id: programs
            anchors {
                left: busyTitle.right
                leftMargin: 24
                right: parent.right
                verticalCenter: parent.verticalCenter
            }

            Repeater {
                model: 3

                // Fixed places, so nothing moves when the names change
                Item {
                    id: program
                    required property int index
                    readonly property var entry: performance.busiest[index] ?? null
                    width: programs.width / 3
                    height: name.implicitHeight

                    SettingsText {
                        id: name
                        width: Math.min(implicitWidth, parent.width - 60)
                        elide: Text.ElideRight
                        text: program.entry?.name ?? ""
                    }

                    SettingsText {
                        anchors {
                            left: name.right
                            leftMargin: 8
                        }
                        text: program.entry ? (program.entry.cpu * 100).toFixed(1) : ""
                        color: Theme.accent
                        font.weight: Font.Bold
                    }
                }
            }
        }
    }
}

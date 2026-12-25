// DashboardPerformance.qml
// Load of processor, graphics card and memory, and the busiest processes.

import QtQuick
import qs
import qs.bar.popouts
import qs.settings.controls
import qs.settings.panels

Item {
    id: performance
    signal pageRequested(string page)     // title of a settings page
    readonly property int spacing: 12
    readonly property int historyLength: 40
    property var cpuHistory: []
    property var gpuHistory: []
    property bool byMemory: false

    // ---------- Data ----------
    SystemStats {
        id: stats
    }

    ProcessStats {
        id: list
    }

    Timer {
        interval: 1000
        running: true
        repeat: true
        onTriggered: {
            performance.cpuHistory = performance.cpuHistory.concat(Math.max(0, stats.cpuUsage))
                .slice(-performance.historyLength);
            performance.gpuHistory = performance.gpuHistory.concat(Math.max(0, stats.gpuUsage))
                .slice(-performance.historyLength);
        }
    }

    function percent(fraction) {
        return fraction >= 0 ? Math.round(fraction * 100) + "%" : "–";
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
    Grid {
        id: meters
        width: 380
        height: parent.height
        columns: 2
        spacing: performance.spacing

        Repeater {
            model: [
                { label: "CPU", fraction: stats.cpuUsage, note: performance.degrees(stats.cpuTemperature),
                    history: performance.cpuHistory },
                { label: "GPU", fraction: stats.gpuUsage, note: performance.degrees(stats.gpuTemperature),
                    history: performance.gpuHistory },
                { label: "Memory", fraction: performance.share(stats.memoryUsed, stats.memoryTotal),
                    note: performance.amount(stats.memoryUsed, stats.memoryTotal) },
                { label: "Video memory", fraction: performance.share(stats.vramUsed, stats.vramTotal),
                    note: performance.amount(stats.vramUsed, stats.vramTotal) }
            ]

            DashboardCard {
                id: meter
                onClicked: performance.pageRequested("System Info")
                required property var modelData
                width: (meters.width - meters.spacing) / 2
                height: (meters.height - meters.spacing) / 2

                SettingsText {
                    text: meter.modelData.label
                    color: Theme.textMuted
                }

                SettingsText {
                    y: 22
                    text: performance.percent(meter.modelData.fraction)
                    color: Theme.accent
                    font.pixelSize: 32
                    font.weight: Font.Bold
                }

                SettingsText {
                    anchors.right: parent.right
                    y: 40
                    text: meter.modelData.history ? meter.modelData.note : ""
                    font.pixelSize: Theme.fontSizeSmall
                }

                // Processor and graphics card: the last seconds
                SettingsGraph {
                    visible: meter.modelData.history !== undefined
                    anchors.bottom: parent.bottom
                    height: 50
                    slots: 20
                    spacing: 2
                    values: meter.modelData.history ?? []
                }

                // Memory: amount and a bar
                Column {
                    visible: meter.modelData.history === undefined
                    anchors.bottom: parent.bottom
                    width: parent.width
                    spacing: 8

                    SettingsText {
                        text: meter.modelData.note
                        width: parent.width
                        elide: Text.ElideRight
                        font.pixelSize: Theme.fontSizeSmall
                    }

                    Rectangle {
                        width: parent.width
                        height: 8
                        radius: Theme.corner(4)
                        color: Theme.surfaceHi

                        Rectangle {
                            width: Math.max(height, parent.width * Math.max(0, Math.min(1, meter.modelData.fraction)))
                            height: parent.height
                            radius: parent.radius
                            color: Theme.accent
                        }
                    }
                }
            }
        }
    }

    // ---------- Processes ----------
    DashboardCard {
        id: processCard
        onClicked: performance.pageRequested("System Info")
        anchors {
            left: meters.right
            leftMargin: performance.spacing
            right: parent.right
        }
        height: parent.height

        SettingsText {
            anchors.verticalCenter: sorting.verticalCenter
            text: "Processes"
            color: Theme.accent
            font.weight: Font.Bold
        }

        Row {
            id: sorting
            anchors.right: parent.right
            spacing: 6

            SettingsButton {
                text: "CPU"
                selected: !performance.byMemory
                onClicked: performance.byMemory = false
            }

            SettingsButton {
                text: "Memory"
                selected: performance.byMemory
                onClicked: performance.byMemory = true
            }
        }

        // ---------- List ----------
        Column {
            id: rows
            readonly property int rowHeight: Theme.fontSizeNormal + 14
            anchors {
                top: sorting.bottom
                topMargin: 10
                bottom: parent.bottom
            }
            width: parent.width

            Repeater {
                model: [...list.processes]
                    .sort((a, b) => performance.byMemory ? b.memory - a.memory
                        : b.cpu - a.cpu || b.memory - a.memory)
                    .slice(0, Math.floor(rows.height / rows.rowHeight))

                Item {
                    id: entry
                    required property var modelData
                    width: rows.width
                    height: rows.rowHeight

                    SettingsText {
                        anchors {
                            left: parent.left
                            right: load.left
                            rightMargin: 8
                            verticalCenter: parent.verticalCenter
                        }
                        elide: Text.ElideRight
                        text: entry.modelData.name
                    }

                    SettingsText {
                        id: load
                        anchors {
                            right: amount.left
                            verticalCenter: parent.verticalCenter
                        }
                        width: 60
                        horizontalAlignment: Text.AlignRight
                        text: (entry.modelData.cpu * 100).toFixed(1) + "%"
                        color: performance.byMemory ? Theme.textMuted : Theme.accent
                    }

                    SettingsText {
                        id: amount
                        anchors {
                            right: parent.right
                            verticalCenter: parent.verticalCenter
                        }
                        width: 7 * Theme.fontSizeNormal
                        horizontalAlignment: Text.AlignRight
                        text: Format.bytes(entry.modelData.memory)
                        color: performance.byMemory ? Theme.accent : Theme.textMuted
                    }
                }
            }
        }
    }
}

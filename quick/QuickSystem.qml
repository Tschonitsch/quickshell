// QuickSystem.qml
// Load of processor, graphics card and memory. A click opens the details.

import QtQuick
import qs
import qs.bar.popouts
import qs.settings.controls
import qs.settings.panels

DashboardCard {
    id: card
    height: meters.height + 2 * padding

    SystemStats {
        id: stats
    }

    Row {
        id: meters
        readonly property int gap: 20
        width: parent.width
        spacing: gap

        Repeater {
            // Without a known graphics card only two
            model: [
                { label: "CPU", fraction: stats.cpuUsage },
                { label: "GPU", fraction: stats.gpuUsage },
                { label: "Memory", fraction: stats.memoryTotal > 0 ? stats.memoryUsed / stats.memoryTotal : -1 }
            ].filter(entry => entry.label !== "GPU" || stats.gpuFolder !== "")

            Column {
                id: meter
                required property var modelData
                readonly property int count: stats.gpuFolder !== "" ? 3 : 2
                width: (meters.width - (count - 1) * meters.gap) / count
                spacing: 6

                SettingsText {
                    text: meter.modelData.label
                    color: Theme.textMuted
                    font.pixelSize: Theme.fontSizeSmall
                }

                SettingsText {
                    text: meter.modelData.fraction >= 0
                        ? Math.round(meter.modelData.fraction * 100) + "%" : "–"
                    color: Theme.accent
                    font.pixelSize: 20
                    font.weight: Font.Bold
                }

                Rectangle {
                    width: parent.width
                    height: 6
                    radius: Theme.corner(3)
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

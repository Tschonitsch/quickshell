// LockLoad.qml
// Load of processor, graphics card and memory in rings.

// ---------- Imports ----------
import QtQuick
import qs
import qs.bar
import qs.lock
import qs.settings.controls
// ---------- Imports ----------

LockTile {
    // ---------- Properties ----------
    id: tile
    required property var load          // SystemLoad
    implicitHeight: 146
    // ---------- Properties ----------

    // ---------- Load Values ----------
    Row {
        anchors.fill: parent

        Repeater {
            model: [
                { label: "CPU", kind: "cpu" },
                { label: "GPU", kind: "gpu" },
                { label: "RAM", kind: "memory" }
            ]

            Column {
                id: entry
                required property var modelData
                readonly property real value: tile.load[modelData.kind]
                width: parent.width / 3
                spacing: 10

                LoadRing {
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: 72
                    height: 72
                    thickness: 7
                    fraction: entry.value

                    SettingsText {
                        anchors.centerIn: parent
                        text: entry.value < 0 ? "" : Math.round(entry.value * 100)
                        font.pixelSize: 18
                        font.weight: Font.Bold
                    }
                }

                SettingsText {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: entry.modelData.label
                    color: Theme.textDim
                }
            }
        }
    }
    // ---------- Load Values ----------
}

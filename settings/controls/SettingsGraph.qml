// SettingsGraph.qml
// Small bar graph of recent values, newest on the right.

// ---------- Imports ----------
import QtQuick
import qs
// ---------- Imports ----------

Row {
    // ---------- Properties ----------
    id: graph
    property var values: []
    property int slots: 60          // number of bars
    property real minimumScale: 1   // keeps tiny values from filling the graph

    readonly property real scaleMaximum: Math.max(minimumScale, ...values)

    width: parent ? parent.width : implicitWidth
    height: 48
    spacing: 3
    // ---------- Properties ----------

    // ---------- Bars ----------
    Repeater {
        model: graph.slots

        Item {
            required property int index
            readonly property real value:
                graph.values[graph.values.length - graph.slots + index] ?? 0
            width: (graph.width - graph.spacing * (graph.slots - 1)) / graph.slots
            height: graph.height

            Rectangle {
                anchors.bottom: parent.bottom
                width: parent.width
                height: Math.max(3, parent.height * parent.value / graph.scaleMaximum)
                radius: Theme.corner(Math.min(width, height) / 2)
                color: parent.value > 0 ? Theme.accent : Theme.surfaceHi
            }
        }
    }
    // ---------- Bars ----------
}

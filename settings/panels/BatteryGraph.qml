// BatteryGraph.qml
// Charge during the last days as a filled curve. The mouse shows the value at
// that time.

// ---------- Imports ----------
import QtQuick
import QtQuick.Shapes
import qs
import qs.settings.controls
import qs.config
// ---------- Imports ----------

Item {
    // ---------- Properties ----------
    id: graph
    property var slots: []              // percent, oldest first, null if unknown
    property int days: 7
    property color color: Theme.accent
    readonly property int labelWidth: 44
    readonly property real step: slots.length > 1 ? plot.width / (slots.length - 1) : 0
    readonly property int first: slots.findIndex(value => value !== null)

    implicitHeight: 190
    // ---------- Properties ----------

    // ---------- Point X and Point Y ----------
    function pointX(index) {
        return index * step;
    }

    function pointY(value) {
        return plot.height * (1 - value / 100);
    }
    // ---------- Point X and Point Y ----------

    // ---------- Properties ----------
    // "M x y L x y …" through all known values
    readonly property string line: {
        if (first < 0 || step === 0)
            return "";
        return slots.slice(first).map((value, index) => (index === 0 ? "M" : "L")
            + pointX(first + index).toFixed(1) + " " + pointY(value).toFixed(1)).join(" ");
    }
    // ---------- Properties ----------

    // ---------- Scale ----------
    Repeater {
        model: [100, 50, 0]

        Item {
            id: mark
            required property int modelData
            y: plot.y + graph.pointY(modelData)
            width: graph.width

            Rectangle {
                x: graph.labelWidth
                width: plot.width
                height: 1
                color: Theme.surfaceHi
            }

            SettingsText {
                anchors.verticalCenter: parent.top
                text: mark.modelData
                color: Theme.textMuted
                font.pixelSize: Theme.fontSizeSmall
            }
        }
    }
    // ---------- Scale ----------

    // ---------- Curve ----------
    Item {
        // ---------- Properties ----------
        id: plot
        x: graph.labelWidth
        y: 10
        width: parent.width - x - 8
        height: parent.height - y - 30
        // ---------- Properties ----------

        // ---------- Curve Shape ----------
        Shape {
            anchors.fill: parent
            visible: graph.line !== ""
            preferredRendererType: Shape.CurveRenderer

            ShapePath {
                strokeWidth: -1
                fillColor: Qt.alpha(graph.color, 0.18)

                PathSvg {
                    path: graph.line === "" ? "" : graph.line + " L" + plot.width + " " + plot.height
                        + " L" + graph.pointX(graph.first).toFixed(1) + " " + plot.height + " Z"
                }
            }

            ShapePath {
                strokeWidth: 3
                strokeColor: graph.color
                fillColor: "transparent"
                capStyle: ShapePath.RoundCap
                joinStyle: ShapePath.RoundJoin

                PathSvg {
                    path: graph.line
                }
            }
        }
        // ---------- Curve Shape ----------

        // ---------- Value at the Mouse ----------
        MouseArea {
            id: mouse
            readonly property int slot: graph.step > 0
                ? Math.max(0, Math.min(graph.slots.length - 1, Math.round(mouseX / graph.step))) : 0
            readonly property var value: graph.slots[slot] ?? null
            readonly property bool active: containsMouse && value !== null
            anchors.fill: parent
            hoverEnabled: true

            Rectangle {
                visible: mouse.active
                x: graph.pointX(mouse.slot) - 5
                y: graph.pointY(mouse.value ?? 0) - 5
                width: 10
                height: 10
                radius: 5
                color: graph.color
                border.width: 2
                border.color: Theme.surface
            }

            Rectangle {
                visible: mouse.active
                x: Math.max(0, Math.min(plot.width - width, graph.pointX(mouse.slot) - width / 2))
                y: Math.max(0, graph.pointY(mouse.value ?? 0) - height - 12)
                width: bubble.implicitWidth + 20
                height: 28
                radius: Theme.corner(height / 2)
                color: Theme.surfaceHi

                SettingsText {
                    id: bubble
                    anchors.centerIn: parent
                    text: {
                        const ago = (graph.slots.length - 1 - mouse.slot) / (graph.slots.length - 1);
                        const time = new Date(Date.now() - ago * graph.days * 86400000);
                        return time.toLocaleDateString(Qt.locale("en_US"), "ddd") + " " + TimeText.time(time) + " · " + Math.round(mouse.value ?? 0) + "%";
                    }
                    font.pixelSize: Theme.fontSizeSmall
                }
            }
        }
        // ---------- Value at the Mouse ----------
    }
    // ---------- Curve ----------

    // ---------- Days ----------
    // At noon of every day in the last week
    Repeater {
        model: graph.days

        SettingsText {
            required property int index
            readonly property date noon: {
                const now = new Date();
                return new Date(now.getFullYear(), now.getMonth(), now.getDate() - index, 12);
            }
            readonly property real position: 1 - (Date.now() - noon.getTime()) / (graph.days * 86400000)
            visible: position > 0.02 && position < 0.98
            x: plot.x + plot.width * position - width / 2
            anchors.bottom: parent.bottom
            text: noon.toLocaleDateString(Qt.locale("en_US"), "ddd")
            color: Theme.textMuted
            font.pixelSize: Theme.fontSizeSmall
        }
    }
    // ---------- Days ----------
}

// LoadRing.qml
// Icon in a ring that fills clockwise from the top, full at 1.

import QtQuick
import QtQuick.Shapes
import qs
import qs.bar

Item {
    id: ring
    property string icon
    property real fraction: 0           // 0 to 1
    property color color: Theme.accent
    property real thickness: 2.5
    readonly property real radius: (width - thickness) / 2

    // Glides to the new value
    property real shown: Math.max(0, Math.min(1, fraction))
    Behavior on shown {
        NumberAnimation { duration: 400; easing.type: Easing.OutCubic }
    }

    implicitWidth: 24
    implicitHeight: 24

    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer

        // ---------- Track ----------
        ShapePath {
            strokeWidth: ring.thickness
            strokeColor: Qt.alpha(ring.color, 0.2)
            fillColor: "transparent"

            PathAngleArc {
                centerX: ring.width / 2
                centerY: ring.height / 2
                radiusX: ring.radius
                radiusY: ring.radius
                startAngle: 0
                sweepAngle: 360
            }
        }

        // ---------- Load ----------
        ShapePath {
            strokeWidth: ring.shown > 0 ? ring.thickness : -1
            strokeColor: ring.color
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap

            PathAngleArc {
                centerX: ring.width / 2
                centerY: ring.height / 2
                radiusX: ring.radius
                radiusY: ring.radius
                startAngle: -90
                sweepAngle: 360 * ring.shown
            }
        }
    }

    // ---------- Icon ----------
    BarText {
        anchors.centerIn: parent
        text: ring.icon
        color: ring.color
        font.pixelSize: 12
    }
}

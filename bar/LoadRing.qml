// LoadRing.qml
// Icon in a ring that fills clockwise from the top, full at 1.

// ---------- Imports ----------
import QtQuick
import QtQuick.Shapes
import qs
import qs.bar
// ---------- Imports ----------

Item {
    // ---------- Properties ----------
    id: ring
    property string icon
    property real fraction: 0           // 0 to 1
    property color color: Theme.accent
    property real thickness: 2.5
    property int iconSize: 12
    property real iconOffset: 0         // from the middle, positive is down
    readonly property real radius: (width - thickness) / 2

    // Glides to the new value. In steps of 2 %, which the eye does not tell apart:
    // the load changes all the time and each change would draw the bar anew.
    property real shown: Math.round(Math.max(0, Math.min(1, fraction)) * 50) / 50
    // ---------- Properties ----------
    // ---------- Fade In ----------
    Behavior on shown {
        NumberAnimation { duration: 400; easing.type: Easing.OutCubic }
    }
    // ---------- Fade In ----------

    // ---------- Properties ----------
    implicitWidth: 24
    implicitHeight: 24
    // ---------- Properties ----------

    // ---------- Shape ----------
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
        // ---------- Track ----------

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
        // ---------- Load ----------
    }
    // ---------- Shape ----------

    // ---------- Centered Icon ----------
    CenteredIcon {
        anchors.verticalCenter: parent.verticalCenter
        anchors.verticalCenterOffset: ring.iconOffset
        text: ring.icon
        color: ring.color
        font.pixelSize: ring.iconSize
    }
    // ---------- Centered Icon ----------
}

// BarFillet.qml
// Fills the corner between the bar and the side of the frame with a curve. The
// thin line of both follows it.

// ---------- Imports ----------
import QtQuick
import QtQuick.Shapes
import qs
// ---------- Imports ----------

Shape {
    // ---------- Properties ----------
    id: fillet
    property real size: Theme.frameRadius
    property bool onLeft: true

    preferredRendererType: Shape.CurveRenderer
    transform: Scale { xScale: fillet.onLeft ? 1 : -1 }
    // ---------- Properties ----------

    // ---------- Corner Shape ----------
    ShapePath {
        strokeWidth: -1
        fillColor: Theme.bg
        startX: -1
        startY: -1

        PathLine { x: fillet.size; y: -1 }
        PathLine { x: fillet.size; y: 0 }
        PathArc {
            x: 0
            y: fillet.size
            radiusX: fillet.size
            radiusY: fillet.size
            direction: PathArc.Counterclockwise
        }
        PathLine { x: -1; y: fillet.size }
    }
    // ---------- Corner Shape ----------

    // ---------- Line ----------
    // Lies on the filled side of the curve
    ShapePath {
        id: line
        readonly property real inset: Theme.borderWidth / 2
        strokeWidth: Theme.borderWidth > 0 ? Theme.borderWidth : -1
        strokeColor: Theme.border
        fillColor: "transparent"
        capStyle: ShapePath.FlatCap
        startX: fillet.size
        startY: -inset

        PathArc {
            x: -line.inset
            y: fillet.size
            radiusX: fillet.size + line.inset
            radiusY: fillet.size + line.inset
            direction: PathArc.Counterclockwise
        }
    }
    // ---------- Line ----------
}

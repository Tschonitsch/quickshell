// BarFillet.qml
// Fills the corner between the bar and the side of the frame with a curve.

import QtQuick
import QtQuick.Shapes
import qs

Shape {
    id: fillet
    property real size: Theme.frameRadius
    property bool onLeft: true

    preferredRendererType: Shape.CurveRenderer
    transform: Scale { xScale: fillet.onLeft ? 1 : -1 }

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
}

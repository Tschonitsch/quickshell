// BarJoint.qml
// Smooth transition between the round end of a bar group and the frame above.
// Placed at the center of that end's circle.

import QtQuick
import QtQuick.Shapes
import qs

Shape {
    id: joint
    property real circle: 37            // radius of the group's end
    property real curve: 12             // radius of the transition
    property bool onLeft: false         // left end of the group

    // The curve touches the frame's lower edge as well as the circle.
    readonly property real frame: Theme.frameWidth
    readonly property real reach: Math.sqrt((circle + curve) ** 2 - (frame + curve) ** 2)
    readonly property real touchX: circle * reach / (circle + curve)
    readonly property real touchY: circle * (frame + curve) / (circle + curve)

    preferredRendererType: Shape.CurveRenderer
    transform: Scale { xScale: joint.onLeft ? -1 : 1 }

    ShapePath {
        strokeWidth: -1
        fillColor: Theme.bg
        startX: joint.touchX - 8
        startY: joint.frame - 1

        PathLine { x: joint.reach; y: joint.frame - 1 }
        PathLine { x: joint.reach; y: joint.frame }
        PathArc {
            x: joint.touchX
            y: joint.touchY
            radiusX: joint.curve
            radiusY: joint.curve
            direction: PathArc.Counterclockwise
        }
        PathLine { x: joint.touchX - 8; y: joint.touchY }
    }
}

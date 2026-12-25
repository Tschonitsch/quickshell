// FramePanel.qml
// Surface that grows out of the screen frame and joins it with smooth curves.
// Used for everything that opens at a screen edge. The window has to touch
// that edge and be as large as implicitWidth and implicitHeight.

import QtQuick
import QtQuick.Shapes
import qs
import qs.frame

Item {
    id: panel

    // ---------- Interface ----------
    // Without one of these, it is at the right edge.
    property bool atBottom: false
    property bool atLeft: false
    property bool open: false
    property real contentWidth: 100
    property real contentHeight: 100
    default property alias content: slot.data
    signal closed()                     // completely back in the frame

    // ---------- Geometry ----------
    // "along" runs parallel to the edge, "out" is the distance from it.
    readonly property int curve: Theme.frameRadius
    readonly property real corner: Theme.corner(28)
    readonly property real alongSize: (atBottom ? contentWidth : contentHeight) + 2 * curve
    readonly property real outSize: atBottom ? contentHeight : contentWidth

    property real progress: 0
    readonly property real out: progress * outSize
    readonly property real curveNow: Math.min(curve, out / 2)
    readonly property real cornerNow: Math.min(corner, out / 2)

    implicitWidth: atBottom ? alongSize : outSize + Theme.frameWidth
    implicitHeight: atBottom ? outSize + Theme.frameWidth : alongSize

    // ---------- Animation ----------
    onOpenChanged: {
        slide.to = open ? 1 : 0;
        slide.restart();
    }

    NumberAnimation {
        id: slide
        target: panel
        property: "progress"
        duration: 260
        easing.type: Easing.InOutCubic
        onFinished: {
            if (!panel.open)
                panel.closed();
        }
    }

    // ---------- Shape ----------
    function at(along, distance) {
        return atBottom ? Qt.point(along, height - distance)
            : atLeft ? Qt.point(distance, along)
            : Qt.point(width - distance, along);
    }

    readonly property real line: Theme.frameWidth
    readonly property int inward: atBottom || atLeft ? PathArc.Counterclockwise : PathArc.Clockwise
    readonly property int outward: atBottom || atLeft ? PathArc.Clockwise : PathArc.Counterclockwise

    Shape {
        anchors.fill: parent
        visible: panel.progress > 0
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            strokeWidth: -1
            fillColor: Theme.bg
            startX: panel.at(panel.curve - panel.curveNow, 0).x
            startY: panel.at(panel.curve - panel.curveNow, 0).y

            FrameLine { to: panel.at(panel.curve - panel.curveNow, panel.line) }
            FrameArc {
                to: panel.at(panel.curve, panel.line + panel.curveNow)
                size: panel.curveNow
                direction: panel.inward
            }
            FrameLine { to: panel.at(panel.curve, panel.line + panel.out - panel.cornerNow) }
            FrameArc {
                to: panel.at(panel.curve + panel.cornerNow, panel.line + panel.out)
                size: panel.cornerNow
                direction: panel.outward
            }
            FrameLine { to: panel.at(panel.alongSize - panel.curve - panel.cornerNow, panel.line + panel.out) }
            FrameArc {
                to: panel.at(panel.alongSize - panel.curve, panel.line + panel.out - panel.cornerNow)
                size: panel.cornerNow
                direction: panel.outward
            }
            FrameLine { to: panel.at(panel.alongSize - panel.curve, panel.line + panel.curveNow) }
            FrameArc {
                to: panel.at(panel.alongSize - panel.curve + panel.curveNow, panel.line)
                size: panel.curveNow
                direction: panel.inward
            }
            FrameLine { to: panel.at(panel.alongSize - panel.curve + panel.curveNow, 0) }
        }

        // ---------- Line ----------
        // Same way without the side at the frame, on the filled side of the edge
        ShapePath {
            id: outline
            readonly property real inset: Theme.borderWidth / 2
            readonly property real left: panel.curve + inset
            readonly property real right: panel.alongSize - panel.curve - inset
            readonly property real top: panel.line + panel.out - inset
            readonly property real curveSize: panel.curveNow + inset
            readonly property real cornerSize: Math.max(0, panel.cornerNow - inset)
            strokeWidth: Theme.borderWidth > 0 ? Theme.borderWidth : -1
            strokeColor: Theme.border
            fillColor: "transparent"
            capStyle: ShapePath.FlatCap
            joinStyle: ShapePath.MiterJoin      // for square corners
            startX: panel.at(left - curveSize, panel.line - inset).x
            startY: panel.at(left - curveSize, panel.line - inset).y

            FrameArc {
                to: panel.at(outline.left, panel.line - outline.inset + outline.curveSize)
                size: outline.curveSize
                direction: panel.inward
            }
            FrameLine { to: panel.at(outline.left, outline.top - outline.cornerSize) }
            FrameArc {
                to: panel.at(outline.left + outline.cornerSize, outline.top)
                size: outline.cornerSize
                direction: panel.outward
            }
            FrameLine { to: panel.at(outline.right - outline.cornerSize, outline.top) }
            FrameArc {
                to: panel.at(outline.right, outline.top - outline.cornerSize)
                size: outline.cornerSize
                direction: panel.outward
            }
            FrameLine { to: panel.at(outline.right, panel.line - outline.inset + outline.curveSize) }
            FrameArc {
                to: panel.at(outline.right + outline.curveSize, panel.line - outline.inset)
                size: outline.curveSize
                direction: panel.inward
            }
        }
    }

    // ---------- Content ----------
    // Moves with the outer edge, so it is pushed out of the frame.
    Item {
        id: slot
        visible: panel.progress > 0
        x: panel.atBottom ? panel.curve
            : panel.atLeft ? panel.line + panel.out - panel.contentWidth
            : panel.width - panel.line - panel.out
        y: panel.atBottom ? panel.height - panel.line - panel.out : panel.curve
        width: panel.contentWidth
        height: panel.contentHeight
    }
}

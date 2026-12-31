// FramePanel.qml
// Surface that grows out of the screen frame and joins it with smooth curves.
// Used for everything that opens at a screen edge. The window has to touch
// that edge and be as large as implicitWidth and implicitHeight. It opens like
// the panels of the bar, see PanelMotion.qml.

// ---------- Imports ----------
import QtQuick
import QtQuick.Shapes
import qs
import qs.bar
import qs.config
import qs.frame
// ---------- Imports ----------

Item {
    // ---------- Properties ----------
    id: panel
    // ---------- Properties ----------

    // ---------- Interface ----------
    // Without one of these, it is at the right edge.
    property bool atBottom: false
    property bool atLeft: false
    property bool open: false
    property real contentWidth: 100
    property real contentHeight: 100
    default property alias content: slot.data
    signal closed()                     // completely back in the frame
    // ---------- Interface ----------

    // ---------- Geometry ----------
    // "along" runs parallel to the edge, "out" is the distance from it.
    readonly property int curve: Theme.frameRadius
    readonly property real corner: Theme.corner(28)
    readonly property real alongSize: (atBottom ? contentWidth : contentHeight) + 2 * curve
    readonly property real outSize: atBottom ? contentHeight : contentWidth

    property real progress: 0
    readonly property real shift: style === "slide" ? out : outSize      // of the content
    // Slide and blocks grow out of the frame, the others have their size at once.
    readonly property real out: outSize * (style === "slide" ? progress
        : style === "blocks" ? PanelMotion.blocksGrown(progress)
        : progress > 0 ? 1 : 0)
    readonly property real curveNow: Math.min(curve, out / 2)
    readonly property real cornerNow: Math.min(corner, out / 2)

    implicitWidth: atBottom ? alongSize : outSize + Theme.frameWidth
    implicitHeight: atBottom ? outSize + Theme.frameWidth : alongSize
    // ---------- Geometry ----------

    // ---------- Animation ----------
    property string style: Config.bar.animation
    // The parts of "blocks" come from the screen edge, the window ends elsewhere.
    readonly property point blockFrom: atBottom ? Qt.point(0, 1) : Qt.point(atLeft ? -1 : 1, 0)
    readonly property real reveal: progress
    readonly property bool shaping: PanelMotion.outlined(style) && progress > 0 && progress < 1

    onOpenChanged: {
        if (open && style === "blocks")
            PanelMotion.split(slot, panel);
        slide.to = open ? 1 : 0;
        slide.duration = open ? PanelMotion.openTime(style) : PanelMotion.closeTime(style);
        slide.easing.type = style === "slide" ? Easing.InOutCubic : Easing.Linear;
        slide.restart();
    }

    NumberAnimation {
        id: slide
        target: panel
        property: "progress"
        onFinished: {
            if (!panel.open)
                panel.closed();
        }
    }
    // ---------- Animation ----------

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
        // ---------- Properties ----------
        anchors.fill: parent
        visible: panel.progress > 0 && !panel.shaping
        preferredRendererType: Shape.CurveRenderer
        // ---------- Properties ----------

        // ---------- Fill Path ----------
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
        // ---------- Fill Path ----------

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
        // ---------- Line ----------
    }
    // ---------- Shape ----------

    // ---------- Outline on the Way ----------
    // Drawn as if the edge were above, then turned to where the edge is.
    readonly property var motion: shaping
        ? PanelMotion.outline(style, progress, alongSize - 2 * curve, outSize,
            alongSize / 2 - curve, alongSize / 2 - curve - 80, 160,
            { curve: curve, left: curve, right: curve, lowLeft: corner, lowRight: corner, fits: true })
        : { path: "", left: 0, right: 0 }

    Item {
        visible: panel.shaping
        transform: Matrix4x4 {
            matrix: panel.atBottom
                ? Qt.matrix4x4(1, 0, 0, panel.curve, 0, -1, 0, panel.height - panel.line, 0, 0, 1, 0, 0, 0, 0, 1)
                : panel.atLeft
                ? Qt.matrix4x4(0, 1, 0, panel.line, 1, 0, 0, panel.curve, 0, 0, 1, 0, 0, 0, 0, 1)
                : Qt.matrix4x4(0, -1, 0, panel.width - panel.line, 1, 0, 0, panel.curve, 0, 0, 1, 0, 0, 0, 0, 1)
        }

        // Covers the frame and its line, only as far as the panel is at it
        Rectangle {
            x: panel.motion.left
            y: -height
            width: panel.motion.right - panel.motion.left
            height: panel.line
            color: Theme.bg
        }
        Shape {
            preferredRendererType: Shape.CurveRenderer

            ShapePath {
                fillColor: Theme.bg
                strokeColor: Theme.border
                strokeWidth: Theme.borderWidth > 0 ? Theme.borderWidth : -1
                PathSvg { path: panel.motion.path }
            }
        }
    }
    // ---------- Outline on the Way ----------

    // ---------- Content ----------
    // Moves with the outer edge, so it is pushed out of the frame.
    Item {
        id: slot
        visible: panel.progress > 0
        opacity: PanelMotion.contentShown(panel.style, panel.progress)
        x: panel.atBottom ? panel.curve
            : panel.atLeft ? panel.line + panel.shift - panel.contentWidth
            : panel.width - panel.line - panel.shift
        y: panel.atBottom ? panel.height - panel.line - panel.shift : panel.curve
        width: panel.contentWidth
        height: panel.contentHeight
    }
    // ---------- Content ----------
}

// BarPopout.qml
// Panel that grows out of the bar below the item under the mouse. Moving on to
// the next item moves the panel there and cross-fades its content. Below the
// items at the sides it joins the screen frame, so switching between them hardly
// moves it. How it meets the frame follows from where its sides
// are at the moment, so it changes smoothly on the way. The corners of the bar
// are drawn in Bar.qml, with the sizes given here.
// How it opens is chosen under Appearance. Everything follows "reveal", which
// runs from 0 (closed) to 1 (open) and back.

// ---------- Imports ----------
import QtQuick
import QtQuick.Shapes
import qs
import qs.bar
import qs.config
// ---------- Imports ----------

Item {
    // ---------- Properties ----------
    id: popout
    // ---------- Properties ----------

    // ---------- Options ----------
    readonly property int padding: 18
    readonly property real curve: Theme.corner(16)      // transition to the bar
    // At least, to the frame. Room for that transition and the frame's corner.
    readonly property real gap: Math.max(32, curve + Theme.frameRadius)
    readonly property real corner: Theme.corner(24)
    readonly property int openDelay: 120
    readonly property int closeDelay: 250
    readonly property int duration: PanelMotion.time(260)
    readonly property int fadeOut: 80           // the content that is left
    // "slide", "genie", "drop", "rubber", "capsule", "blocks" or "ink"
    readonly property string style: Config.bar.animation
    // ---------- Options ----------
    
    // ---------- State ----------
    property Item source: null                  // item under the mouse
    property Component page: null
    property bool sourceHovered: false
    property bool open: false
    property real center: 0
    property real itemLeft: 0                    // of the item under the mouse
    property bool settled: false                // has reached its full height
    readonly property alias area: body          // accepts the mouse
    // The mouse is over a page with tabs, which Tab switches.
    readonly property bool wantsKeys: open && hover.hovered && !!loader.item?.usesTab
    // The content is in one of two loaders, so the old one can fade out.
    property int slot: 0
    readonly property Loader loader: slot === 0 ? first : second
    // ---------- State ----------

    // ---------- Open and Close ----------
    function enter(item, component) {
        source = item;
        sourceHovered = true;
        closeTimer.stop();
        if (open)
            show(item, component);
        else
            openTimer.restart();
    }

    function leave(item) {
        if (item !== source)
            return;
        sourceHovered = false;
        openTimer.stop();
        closeTimer.restart();
    }

    function show(item, component) {
        // Under the middle of the item, unless it names another place
        center = item.mapToItem(popout, item.panelCenter ?? item.width / 2, 0).x;
        itemLeft = item.mapToItem(popout, 0, 0).x;
        if (component !== page) {
            const next = slot === 0 ? second : first;
            next.sourceComponent = component;
            slot = 1 - slot;
            page = component;
        }
        open = true;
    }

    function close() {
        openTimer.stop();
        open = false;
    }

    Timer {
        id: openTimer
        interval: popout.openDelay
        onTriggered: popout.show(popout.source, popout.source.details)
    }

    Timer {
        id: closeTimer
        interval: popout.closeDelay
        onTriggered: {
            if (loader.item?.keepOpen)
                restart();
            else if (!popout.sourceHovered && !hover.hovered)
                popout.close();
        }
    }

    // Reopened before it began to close, "reveal" does not change then.
    onOpenChanged: {
        settled = open && reveal === 1;
        if (open)
            split();
    }
    // ---------- Open and Close ----------

    // ---------- Progress ----------
    property real reveal: open ? 1 : 0
    onRevealChanged: {
        if (open && reveal === 1 && loader.item)
            settled = true;
    }

    Behavior on reveal {
        id: revealing
        NumberAnimation {
            readonly property bool opening: revealing.targetValue > 0
            duration: opening ? PanelMotion.openTime(popout.style) : PanelMotion.closeTime(popout.style)
            // The others ease each of their steps themselves.
            easing.type: popout.style === "slide" ? Easing.OutCubic : Easing.Linear
        }
    }

    // Full size and place of the panel. They only move while it is already open.
    property real atX: bodyX
    property real atWidth: bodyWidth
    property real atHeight: fullHeight

    Behavior on atX {
        enabled: body.height > 1
        NumberAnimation { duration: popout.duration; easing.type: Easing.OutCubic }
    }
    Behavior on atWidth {
        enabled: body.height > 1
        NumberAnimation { duration: popout.duration; easing.type: Easing.OutCubic }
    }
    Behavior on atHeight {
        enabled: body.height > 1
        NumberAnimation { duration: popout.duration; easing.type: Easing.OutCubic }
    }
    // ---------- Progress ----------

    // ---------- Shape ----------
    // Some draw an outline of their own until they are open.
    readonly property bool outlined: PanelMotion.outlined(style)
    readonly property bool shaping: outlined && reveal > 0 && reveal < 1
    readonly property var outline: {
        if (!shaping)
            return { path: "", left: 0, right: 0 };
        const left = atX - Theme.frameWidth;
        const right = width - Theme.frameWidth - atX - atWidth;
        const radii = {
            curve: curve,
            left: curveAt(left), right: curveAt(right),
            lowLeft: Math.max(0, Math.min(corner, left)), lowRight: Math.max(0, Math.min(corner, right))
        };
        return PanelMotion.outline(style, reveal, atWidth, atHeight, center - atX,
            itemLeft - atX, source?.width ?? 0, radii);
    }
    // ---------- Shape ----------

    // ---------- Rectangle ----------
    // Only slide and blocks grow it, the others have their full size at once.
    readonly property real shownHeight: {
        if (reveal <= 0)
            return 0;
        if (style === "blocks")
            return atHeight * PanelMotion.blocksGrown(reveal);
        if (style === "slide")
            return atHeight * reveal;
        return atHeight;
    }
    // How much of the content and of the curves to the bar and frame is there
    readonly property real contentShown: PanelMotion.contentShown(style, reveal)
    readonly property real joined: style === "slide" || style === "blocks" ? 1
        : PanelMotion.part(reveal, 0.8, 1)
    // Of the curves to the bar. An outline draws its own until it is open.
    readonly property real joinedTop: !outlined ? joined : shaping ? 0 : 1
    // ---------- Rectangle ----------

    // ---------- Blocks ----------
    function split() {
        if (style === "blocks" && loader.item)
            PanelMotion.split(loader.item, popout);
    }
    // ---------- Blocks ----------

    // ---------- Geometry ----------
    readonly property real fullHeight: (loader.item?.implicitHeight ?? 0) + 2 * padding
    readonly property real pageWidth: (loader.item?.width ?? 0) + 2 * padding
    // It joins the frame when it then still lies below its item, or when there is
    // no room for a gap. Items in the middle, like the clock, keep it centered.
    readonly property real reach: Theme.frameWidth + pageWidth - padding
    readonly property bool atRight: center + pageWidth / 2 > width - Theme.frameWidth - gap
        || center > width / 2 + 1 && width - center < reach
    readonly property bool atLeft: !atRight
        && (center - pageWidth / 2 < Theme.frameWidth + gap
            || center < width / 2 - 1 && center < reach)
    readonly property real bodyWidth: pageWidth + (atLeft || atRight ? Theme.frameWidth : 0)
    readonly property real bodyX: atRight ? width - bodyWidth
        : atLeft ? 0 : Math.max(Theme.frameWidth + gap, center - bodyWidth / 2)
    // ---------- Geometry ----------

    // ---------- Sides ----------
    // Space between a side of the panel and the frame, negative while it is over
    // the frame.
    readonly property real leftSpace: body.x - Theme.frameWidth
    readonly property real rightSpace: width - Theme.frameWidth - body.x - body.width
    // Parts of the panel that lie over the frame
    readonly property real leftOver: Math.max(0, Math.min(Theme.frameWidth, -leftSpace))
    readonly property real rightOver: Math.max(0, Math.min(Theme.frameWidth, -rightSpace))

    // Between a side of the panel and the frame, the curve to the bar and the
    // corner of the frame lie next to each other. With too little space both get
    // smaller, so they never overlap.
    function room(space) {
        return Math.max(0, Math.min(1, space / Math.max(1, curve + Theme.frameRadius)));
    }
    function topCurve(space) {
        return Math.min(curve * room(space) * joinedTop, body.height / 2);
    }
    function curveAt(space) {
        return Math.min(curve * room(space), atHeight / 2);
    }
    function frameCorner(space) {
        // A panel that only starts to open changes it little by little.
        const there = Math.min(1, body.height * joined / Math.max(1, Theme.frameRadius));
        return Theme.frameRadius * (1 - (1 - room(space)) * there);
    }
    readonly property real leftCorner: frameCorner(leftSpace)
    readonly property real rightCorner: frameCorner(rightSpace)
    function bottomCorner(space) {
        return Math.max(0, Math.min(corner, space, body.height / 2));
    }
    // ---------- Sides ----------

    // ---------- Opening ----------
    // Covers the line of the bar, so the panel is open to it: only as far as
    // the panel is at the bar.
    Rectangle {
        visible: body.visible
        x: popout.shaping ? popout.atX + popout.outline.left : body.x
        y: -height
        width: popout.shaping ? popout.outline.right - popout.outline.left : body.width
        height: Theme.borderWidth
        color: Theme.bg
    }

    // Behind the content, and not cut off by it
    Shape {
        visible: popout.shaping
        x: popout.atX
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            fillColor: Theme.bg
            strokeColor: Theme.border
            strokeWidth: Theme.borderWidth > 0 ? Theme.borderWidth : -1
            PathSvg { path: popout.outline.path }
        }
    }
    // ---------- Opening ----------

    // ---------- Background ----------
    Rectangle {
        // ---------- Properties ----------
        id: body
        x: popout.atX
        width: popout.atWidth
        height: popout.shownHeight
        visible: height > 0
        clip: true
        color: popout.shaping ? "transparent" : Theme.bg
        bottomLeftRadius: popout.bottomCorner(popout.leftSpace)
        bottomRightRadius: popout.bottomCorner(popout.rightSpace)
        // ---------- Properties ----------

        // ---------- On Height Changed ----------
        // The content is only removed after the panel has closed.
        onHeightChanged: {
            if (height === 0 && !popout.open) {
                popout.page = null;
                first.sourceComponent = null;
                second.sourceComponent = null;
            }
        }
        // ---------- On Height Changed ----------

        // ---------- Hover ----------
        HoverHandler {
            id: hover
            onHoveredChanged: {
                if (hovered)
                    closeTimer.stop();
                else
                    closeTimer.restart();
            }
        }
        // ---------- Hover ----------

        // ---------- Content ----------
        Item {
            width: body.width
            height: body.height
            opacity: popout.contentShown

            BarPage {
                id: first
                panel: popout
                current: popout.slot === 0
                onLoaded: popout.split()
            }

            BarPage {
                id: second
                panel: popout
                current: popout.slot === 1
                onLoaded: popout.split()
            }
        }
        // ---------- Content ----------

        // ---------- Line ----------
        // A side over the frame has none: it is outside and cut off.
        Rectangle {
            visible: !popout.shaping
            x: popout.leftSpace < 0 ? -10 : 0
            y: -10
            width: parent.width - x + (popout.rightSpace < 0 ? 10 : 0)
            height: parent.height + 10
            bottomLeftRadius: body.bottomLeftRadius
            bottomRightRadius: body.bottomRightRadius
            color: "transparent"
            border.width: Theme.borderWidth
            border.color: Theme.border
        }

        // No line on the frame at the side
        Rectangle {
            visible: popout.leftOver > 0
            anchors.bottom: parent.bottom
            width: popout.leftOver
            height: Theme.borderWidth
            color: Theme.bg
        }

        Rectangle {
            visible: popout.rightOver > 0
            x: parent.width - width
            anchors.bottom: parent.bottom
            width: popout.rightOver
            height: Theme.borderWidth
            color: Theme.bg
        }
        // ---------- Line ----------
    }
    // ---------- Background ----------

    // ---------- Transitions ----------
    // To the bar, while there is space beside the panel
    BarFillet {
        visible: body.visible && size > 0
        x: body.x
        size: popout.topCurve(popout.leftSpace)
        onLeft: false
    }

    BarFillet {
        visible: body.visible && size > 0
        x: body.x + body.width
        size: popout.topCurve(popout.rightSpace)
    }

    // To the frame, as far as the panel lies over it
    BarFillet {
        visible: body.visible && size > 0
        x: Theme.frameWidth
        y: body.height
        size: Theme.frameRadius * popout.leftOver / Theme.frameWidth * popout.joined
    }

    BarFillet {
        visible: body.visible && size > 0
        x: popout.width - Theme.frameWidth
        y: body.height
        size: Theme.frameRadius * popout.rightOver / Theme.frameWidth * popout.joined
        onLeft: false
    }
    // ---------- Transitions ----------
}

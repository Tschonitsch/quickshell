// BarPopout.qml
// Panel that grows out of the bar below the item under the mouse. Moving on to
// the next item moves the panel there and cross-fades its content. Below the
// items at the sides it joins the screen frame, so switching between them hardly
// moves it. How it meets the frame follows from where its sides
// are at the moment, so it changes smoothly on the way. The corners of the bar
// are drawn in Bar.qml, with the sizes given here.

import QtQuick
import qs
import qs.bar

Item {
    id: popout

    // ---------- Options ----------
    readonly property int padding: 18
    readonly property real curve: Theme.corner(16)      // transition to the bar
    // At least, to the frame. Room for that transition and the frame's corner.
    readonly property real gap: Math.max(32, curve + Theme.frameRadius)
    readonly property real corner: Theme.corner(24)
    readonly property int openDelay: 120
    readonly property int closeDelay: 250
    readonly property int duration: 260
    readonly property int fadeOut: 80           // the content that is left

    // ---------- State ----------
    property Item source: null                  // item under the mouse
    property Component page: null
    property bool sourceHovered: false
    property bool open: false
    property real center: 0
    property bool settled: false                // has reached its full height
    readonly property alias area: body          // accepts the mouse
    // The mouse is over a page with tabs, which Tab switches.
    readonly property bool wantsKeys: open && hover.hovered && !!loader.item?.usesTab
    // The content is in one of two loaders, so the old one can fade out.
    property int slot: 0
    readonly property Loader loader: slot === 0 ? first : second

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
        center = item.mapToItem(popout, item.width / 2, 0).x;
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

    onOpenChanged: {
        if (!open)
            settled = false;
    }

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
        return Math.min(curve * room(space), body.height / 2);
    }
    function frameCorner(space) {
        // A panel that only starts to open changes it little by little.
        const there = Math.min(1, body.height / Math.max(1, Theme.frameRadius));
        return Theme.frameRadius * (1 - (1 - room(space)) * there);
    }
    readonly property real leftCorner: frameCorner(leftSpace)
    readonly property real rightCorner: frameCorner(rightSpace)
    function bottomCorner(space) {
        return Math.max(0, Math.min(corner, space, body.height / 2));
    }

    // ---------- Opening ----------
    // Covers the line of the bar, so the panel is open to it.
    Rectangle {
        visible: body.visible
        x: body.x
        y: -height
        width: body.width
        height: Theme.borderWidth
        color: Theme.bg
    }

    // ---------- Background ----------
    Rectangle {
        id: body
        x: popout.bodyX
        width: popout.bodyWidth
        height: popout.open ? popout.fullHeight : 0
        visible: height > 0
        clip: true
        color: Theme.bg
        bottomLeftRadius: popout.bottomCorner(popout.leftSpace)
        bottomRightRadius: popout.bottomCorner(popout.rightSpace)

        // The content is only removed after the panel has closed.
        onHeightChanged: {
            if (height === 0 && !popout.open) {
                popout.page = null;
                first.sourceComponent = null;
                second.sourceComponent = null;
            } else if (popout.open && popout.loader.item && height === popout.fullHeight)
                popout.settled = true;
        }

        // Moves only while it is already open.
        Behavior on x {
            enabled: body.height > 1
            NumberAnimation { duration: popout.duration; easing.type: Easing.OutCubic }
        }
        Behavior on width {
            enabled: body.height > 1
            NumberAnimation { duration: popout.duration; easing.type: Easing.OutCubic }
        }
        Behavior on height {
            NumberAnimation { duration: popout.duration; easing.type: Easing.OutCubic }
        }

        HoverHandler {
            id: hover
            onHoveredChanged: {
                if (hovered)
                    closeTimer.stop();
                else
                    closeTimer.restart();
            }
        }

        // ---------- Content ----------
        BarPage {
            id: first
            panel: popout
            current: popout.slot === 0
        }

        BarPage {
            id: second
            panel: popout
            current: popout.slot === 1
        }

        // ---------- Line ----------
        // A side over the frame has none: it is outside and cut off.
        Rectangle {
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
    }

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
        size: Theme.frameRadius * popout.leftOver / Theme.frameWidth
    }

    BarFillet {
        visible: body.visible && size > 0
        x: popout.width - Theme.frameWidth
        y: body.height
        size: Theme.frameRadius * popout.rightOver / Theme.frameWidth
        onLeft: false
    }
}

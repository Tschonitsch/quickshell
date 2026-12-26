// BarPopout.qml
// Panel that grows out of the bar below the item under the mouse. Moving on to
// the next item moves the panel there and swaps its content. At both sides it
// joins the screen frame.

import QtQuick
import qs
import qs.bar

Item {
    id: popout

    // ---------- Options ----------
    readonly property int padding: 18
    readonly property int gap: 32               // at least, to the frame
    readonly property real curve: Theme.corner(16)      // transition to the bar
    readonly property real corner: Theme.corner(24)
    readonly property int openDelay: 120
    readonly property int closeDelay: 250
    readonly property int duration: 260

    // ---------- State ----------
    property Item source: null                  // item under the mouse
    property Component page: null
    property bool sourceHovered: false
    property bool open: false
    property real center: 0
    property bool offFrame: false               // keeps the gap on the left
    property bool settled: false                // has reached its full height
    readonly property alias area: body          // accepts the mouse
    // The mouse is over a page with tabs, which Tab switches.
    readonly property bool wantsKeys: open && hover.hovered && !!loader.item?.usesTab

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
        offFrame = !!item.panelOffFrame;
        page = component;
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
    // Too close to the frame for a gap of its own: continue into it.
    readonly property bool atRight: center + pageWidth / 2 > width - Theme.frameWidth - gap
    readonly property bool atLeft: !offFrame && !atRight
        && center - pageWidth / 2 < Theme.frameWidth + gap
    readonly property real bodyWidth: pageWidth + (atLeft || atRight ? Theme.frameWidth : 0)
    readonly property real bodyX: atRight ? width - bodyWidth
        : atLeft ? 0 : Math.max(Theme.frameWidth + gap, center - bodyWidth / 2)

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
        bottomLeftRadius: popout.atLeft ? 0 : Math.min(popout.corner, height / 2)
        bottomRightRadius: popout.atRight ? 0 : Math.min(popout.corner, height / 2)

        // The content is only removed after the panel has closed.
        onHeightChanged: {
            if (height === 0 && !popout.open)
                popout.page = null;
            else if (popout.open && loader.item && height === popout.fullHeight)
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
        Loader {
            id: loader
            x: popout.padding + (popout.atLeft ? Theme.frameWidth : 0)
            // Attached to the lower edge, so it slides out of the bar. Once open it
            // stays where it is when its height changes, e.g. for a list.
            y: popout.settled ? popout.padding : body.height - height - popout.padding
            sourceComponent: popout.page
            onLoaded: fade.restart()

            NumberAnimation {
                id: fade
                target: loader
                property: "opacity"
                from: 0
                to: 1
                duration: popout.duration
            }
        }

        // ---------- Line ----------
        // The sides that do not belong to it are outside and cut off.
        Rectangle {
            x: popout.atLeft ? -10 : 0
            y: -10
            width: parent.width + (popout.atLeft || popout.atRight ? 10 : 0)
            height: parent.height + 10
            bottomLeftRadius: body.bottomLeftRadius
            bottomRightRadius: body.bottomRightRadius
            color: "transparent"
            border.width: Theme.borderWidth
            border.color: Theme.border
        }

        // No line on the frame at the side
        Rectangle {
            visible: popout.atLeft || popout.atRight
            x: popout.atLeft ? 0 : parent.width - width
            anchors.bottom: parent.bottom
            width: Theme.frameWidth
            height: Theme.borderWidth
            color: Theme.bg
        }
    }

    // ---------- Transitions ----------
    BarFillet {
        visible: body.visible && !popout.atLeft
        x: body.x
        size: Math.min(popout.curve, body.height / 2)
        onLeft: false
    }

    BarFillet {
        visible: body.visible && !popout.atRight
        x: body.x + body.width
        size: Math.min(popout.curve, body.height / 2)
    }

    BarFillet {
        visible: body.visible && popout.atLeft
        x: Theme.frameWidth
        y: body.height
        size: Theme.frameRadius
    }

    BarFillet {
        visible: body.visible && popout.atRight
        x: popout.width - Theme.frameWidth
        y: body.height
        size: Theme.frameRadius
        onLeft: false
    }
}

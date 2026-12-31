// HoverGlide.qml
// A faint light under the mouse that glides from button to button, stretched on
// the way like the line of the tabs. Goes into a Row, Column or Grid of buttons.
// It has no size, so these give it no place, but also do not draw it. So the
// light lives in the button under the mouse.

// ---------- Imports ----------
import QtQuick
import qs
// ---------- Imports ----------

Item {
    // ---------- Properties ----------
    id: glide
    property int inset: 0               // smaller than the button by this
    property real round: -1             // corner radius, -1 takes the one of the button
    property bool held: false           // no light, while a button is dragged
    // ---------- Properties ----------

    // ---------- Target ----------
    property Item target: null
    property Item holder: null           // the last target, the light fades out on it
    // A button filled with the accent needs more light to show it.
    readonly property bool bright: !!(holder?.on || holder?.selected)
    property real leftEdge: 0
    property real rightEdge: 0
    property real topEdge: 0
    property real bottomEdge: 0
    property bool moving: false         // not when it appears
    // The edge in front runs ahead, the other one follows.
    readonly property int ahead: 130
    readonly property int behind: 260
    property int leftTime: ahead
    property int rightTime: ahead
    property int topTime: ahead
    property int bottomTime: ahead

    // Forgets the button, as it moves away.
    function release() {
        target = null;
        if (holder)
            holder.z = 0;
        holder = null;
    }

    function follow(point) {
        if (held)
            return;
        const item = parent.childAt(point.x, point.y);
        // In a gap it stays on the last button.
        if (!item || item === target || !item.enabled)
            return;
        moving = target !== null;
        const right = item.x > leftEdge, down = item.y > topEdge;
        leftTime = right ? behind : ahead;
        rightTime = right ? ahead : behind;
        topTime = down ? behind : ahead;
        bottomTime = down ? ahead : behind;
        target = item;
        // Above its neighbors, so the light is not hidden on its way.
        if (holder)
            holder.z = 0;
        holder = item;
        holder.z = 1;
        leftEdge = item.x;
        rightEdge = item.x + item.width;
        topEdge = item.y;
        bottomEdge = item.y + item.height;
    }

    HoverHandler {
        id: mouse
        parent: glide.parent
        onPointChanged: {
            if (hovered)
                glide.follow(point.position);
        }
        onHoveredChanged: {
            if (!hovered)
                glide.target = null;
        }
    }

    Behavior on leftEdge {
        enabled: glide.moving
        NumberAnimation { duration: glide.leftTime; easing.type: Easing.OutCubic }
    }
    Behavior on rightEdge {
        enabled: glide.moving
        NumberAnimation { duration: glide.rightTime; easing.type: Easing.OutCubic }
    }
    Behavior on topEdge {
        enabled: glide.moving
        NumberAnimation { duration: glide.topTime; easing.type: Easing.OutCubic }
    }
    Behavior on bottomEdge {
        enabled: glide.moving
        NumberAnimation { duration: glide.bottomTime; easing.type: Easing.OutCubic }
    }
    // ---------- Target ----------

    // ---------- Light ----------
    Rectangle {
        parent: glide.holder ?? glide
        x: glide.leftEdge - (glide.holder?.x ?? 0) + glide.inset
        y: glide.topEdge - (glide.holder?.y ?? 0) + glide.inset
        width: Math.max(0, glide.rightEdge - glide.leftEdge - 2 * glide.inset)
        height: Math.max(0, glide.bottomEdge - glide.topEdge - 2 * glide.inset)
        radius: glide.round >= 0 ? glide.round : glide.holder?.radius ?? 0
        color: glide.bright ? "white" : Theme.text
        opacity: !glide.target ? 0 : glide.bright ? 0.25 : 0.1

        Behavior on opacity {
            NumberAnimation { duration: 180 }
        }
    }
    // ---------- Light ----------
}

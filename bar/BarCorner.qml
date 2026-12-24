// BarCorner.qml
// Group that sits directly in the upper left or right corner of the screen, only
// the inner lower corner is round.

import QtQuick
import qs

Item {
    id: corner
    default property alias content: slot.data
    property bool onLeft: true
    readonly property int outerPadding: 18
    readonly property int innerPadding: 26

    anchors.left: onLeft ? parent.left : undefined
    anchors.right: onLeft ? undefined : parent.right
    width: slot.width + outerPadding + innerPadding
    height: parent.height

    // Extends beyond the screen, which hides the other round corners.
    Rectangle {
        x: corner.onLeft ? -radius : 0
        y: -parent.height
        width: parent.width + radius
        height: parent.height * 2
        radius: parent.height
        color: Theme.bg
    }

    // ---------- Transitions to the Frame ----------
    BarJoint {
        x: corner.onLeft ? corner.width - circle : circle
        circle: corner.height
        onLeft: !corner.onLeft
    }

    BarFillet {
        x: corner.onLeft ? Theme.frameWidth : corner.width - Theme.frameWidth
        y: corner.height
        onLeft: corner.onLeft
    }

    Item {
        id: slot
        x: corner.onLeft ? corner.outerPadding : corner.innerPadding
        width: childrenRect.width
        height: parent.height
    }
}

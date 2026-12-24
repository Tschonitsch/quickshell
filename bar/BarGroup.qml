// BarGroup.qml
// Rounded, slightly lighter background around items of the bar that belong
// together. It is lower than the bar, but the items keep the full height, so
// the mouse also reaches them at the edge of the screen.

import QtQuick
import qs

Item {
    id: group
    default property alias content: row.data
    property alias spacing: row.spacing
    property int leftPadding: 14
    property int rightPadding: 14
    property real maximumWidth: Infinity    // longer content is cut off

    width: Math.min(row.implicitWidth + leftPadding + rightPadding, maximumWidth)
    height: parent ? parent.height : 42

    // ---------- Background ----------
    Rectangle {
        anchors.verticalCenter: parent.verticalCenter
        width: parent.width
        height: 32
        radius: Theme.corner(height / 2)
        color: Theme.surface
    }

    // ---------- Items ----------
    Item {
        x: group.leftPadding
        width: parent.width - group.leftPadding - group.rightPadding
        height: parent.height
        clip: true

        Row {
            id: row
            height: parent.height
        }
    }
}

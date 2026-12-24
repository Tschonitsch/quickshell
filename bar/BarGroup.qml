// BarGroup.qml
// Round, slightly lighter background for items of the bar that belong together.
// Takes no space while it is empty.

import QtQuick
import qs

Rectangle {
    id: group
    default property alias content: row.data
    property alias spacing: row.spacing
    property int padding: 8
    readonly property bool filled: row.implicitWidth > 0

    anchors.verticalCenter: parent ? parent.verticalCenter : undefined
    width: filled ? row.implicitWidth + 2 * padding : 0
    height: 29
    radius: height / 2
    // Not "visible": a hidden row would never notice its first item.
    opacity: filled ? 1 : 0
    color: Theme.surface

    Row {
        id: row
        x: group.padding
        height: parent.height
    }
}

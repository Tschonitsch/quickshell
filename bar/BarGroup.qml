// BarGroup.qml
// Buttons of the bar that belong together, on a shared rounded background.

import QtQuick
import qs

Item {
    id: group
    default property alias content: row.data

    implicitWidth: row.width

    Rectangle {
        anchors.verticalCenter: parent.verticalCenter
        width: parent.width
        height: 30
        radius: Theme.corner(30)
        color: Theme.surface
    }

    Row {
        id: row
        height: parent.height
    }
}

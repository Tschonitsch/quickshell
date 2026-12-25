// BarGroup.qml
// Buttons of the bar that belong together, on a shared rounded background.

import QtQuick

Item {
    id: group
    default property alias content: row.data

    implicitWidth: row.width

    BarPill {
        anchors.verticalCenter: parent.verticalCenter
        width: parent.width
    }

    Row {
        id: row
        height: parent.height
    }
}

// BarGroup.qml
// Buttons of the bar that belong together, on a shared rounded background.

import QtQuick

Item {
    id: group
    default property alias content: row.data

    property real skip: 0               // width on the left without background
    property bool backed: true

    implicitWidth: row.width

    BarPill {
        anchors.verticalCenter: parent.verticalCenter
        visible: group.backed
        x: group.skip
        width: parent.width - group.skip
    }

    Row {
        id: row
        height: parent.height
    }
}

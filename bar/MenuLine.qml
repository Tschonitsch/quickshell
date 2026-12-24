// MenuLine.qml
// Line between parts of a menu of the bar.

import QtQuick
import qs

Item {
    width: parent ? parent.width : implicitWidth
    height: 9

    Rectangle {
        anchors.centerIn: parent
        width: parent.width - 24
        height: 1
        color: Theme.border
    }
}

// LockTile.qml
// Rounded area on the card of the lock screen.

import QtQuick
import qs

Rectangle {
    default property alias content: inside.data
    readonly property int padding: 20

    radius: Theme.corner(28)
    color: Theme.surface

    Item {
        id: inside
        anchors.fill: parent
        anchors.margins: parent.padding
    }
}

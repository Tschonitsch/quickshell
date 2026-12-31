// LockTile.qml
// Rounded area on the card of the lock screen.

// ---------- Imports ----------
import QtQuick
import qs
// ---------- Imports ----------

Rectangle {
    // ---------- Properties ----------
    default property alias content: inside.data
    readonly property int padding: 20

    radius: Theme.corner(28)
    color: Theme.surface
    // ---------- Properties ----------

    // ---------- Inside ----------
    Item {
        id: inside
        anchors.fill: parent
        anchors.margins: parent.padding
    }
    // ---------- Inside ----------
}

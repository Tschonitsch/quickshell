// MenuLine.qml
// Line between parts of a menu of the bar.

// ---------- Imports ----------
import QtQuick
import qs
// ---------- Imports ----------

Item {
    // ---------- Properties ----------
    width: parent ? parent.width : implicitWidth
    height: 9
    // ---------- Properties ----------

    // ---------- Separator Line ----------
    Rectangle {
        anchors.centerIn: parent
        width: parent.width - 24
        height: 1
        color: Theme.border
    }
    // ---------- Separator Line ----------
}

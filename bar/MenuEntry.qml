// MenuEntry.qml
// One line in a menu of the bar, see popouts/WindowsPopout.qml.

// ---------- Imports ----------
import QtQuick
import qs
// ---------- Imports ----------

Rectangle {
    // ---------- Properties ----------
    id: entry
    property string label
    property string mark            // icon on the right
    property bool danger: false     // red, for things that cannot be undone
    signal clicked()

    width: parent ? parent.width : implicitWidth
    height: 32
    radius: Theme.corner(14)
    color: mouse.containsMouse && enabled ? Theme.surfaceHi : "transparent"
    opacity: enabled ? 1 : 0.4
    // ---------- Properties ----------

    // ---------- Entry Label ----------
    BarText {
        anchors {
            fill: parent
            leftMargin: 12
            rightMargin: 28
        }
        elide: Text.ElideRight
        text: entry.label
        color: entry.danger ? Theme.error : Theme.text
    }
    // ---------- Entry Label ----------

    // ---------- Entry Mark ----------
    BarText {
        anchors {
            right: parent.right
            rightMargin: 12
            verticalCenter: parent.verticalCenter
        }
        text: entry.mark
    }
    // ---------- Entry Mark ----------

    // ---------- Mouse ----------
    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        onClicked: entry.clicked()
    }
    // ---------- Mouse ----------
}

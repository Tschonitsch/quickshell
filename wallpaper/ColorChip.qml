// ColorChip.qml
// Round filter button with a color dot or an icon. The selected one widens and
// shows name and count.

// ---------- Imports ----------
import QtQuick
import qs
// ---------- Imports ----------

Rectangle {
    // ---------- Properties ----------
    id: chip
    property string name
    property int count: 0
    property color swatch
    property string icon            // replaces the dot
    property bool selected: false
    signal clicked()

    width: selected ? dot.width + 12 + label.implicitWidth + 14 : 32
    height: 32
    radius: Theme.corner(16)
    color: selected || mouse.containsMouse ? Theme.surfaceHi : "transparent"
    clip: true
    // ---------- Properties ----------

    // ---------- Width Animation ----------
    Behavior on width {
        NumberAnimation { duration: 180; easing.type: Easing.OutCubic }
    }
    // ---------- Width Animation ----------
    // ---------- Dot ----------
    Behavior on color {
        ColorAnimation { duration: Theme.animMed }
    }
    // ---------- Dot ----------

    // ---------- Dot ----------
    Rectangle {
        id: dot
        x: 6
        anchors.verticalCenter: parent.verticalCenter
        width: 20
        height: 20
        radius: Theme.corner(10)
        color: chip.icon === "" ? chip.swatch : "transparent"

        Text {
            anchors.centerIn: parent
            text: chip.icon
            color: chip.swatch
            font.family: Theme.fontIcon
            font.pixelSize: 18
        }
    }
    // ---------- Dot ----------

    // ---------- Chip Label ----------
    Text {
        id: label
        anchors {
            left: dot.right
            leftMargin: 8
            verticalCenter: parent.verticalCenter
        }
        opacity: chip.selected ? 1 : 0
        text: chip.name + " " + chip.count
        color: Theme.text
        font.family: Theme.fontMono
        font.pixelSize: Theme.fontSizeSmall
        font.weight: Font.DemiBold

        Behavior on opacity {
            NumberAnimation { duration: Theme.animMed }
        }
    }
    // ---------- Chip Label ----------

    // ---------- Mouse ----------
    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: chip.clicked()
    }
    // ---------- Mouse ----------
}

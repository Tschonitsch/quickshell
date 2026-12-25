// SidebarEntry.qml
// One page in the sidebar of the settings window.

import QtQuick
import qs

Rectangle {
    id: entry
    property string title
    property string icon
    property bool selected: false
    signal clicked()
    readonly property color ink: selected ? Theme.accentText : Theme.text

    height: 40
    radius: Theme.corner(height / 2)
    color: selected ? Theme.accent : mouse.containsMouse ? Theme.surfaceHi : "transparent"

    Behavior on color {
        ColorAnimation { duration: Theme.animMed }
    }

    // ---------- Icon and Title ----------
    Row {
        anchors {
            left: parent.left
            leftMargin: 16
            verticalCenter: parent.verticalCenter
        }
        spacing: 12

        Text {
            anchors.verticalCenter: parent.verticalCenter
            width: 20
            horizontalAlignment: Text.AlignHCenter
            text: entry.icon
            color: entry.ink
            font.family: Theme.fontIcon
            font.pixelSize: Theme.fontSizeLarge
        }

        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: entry.title
            color: entry.ink
            font.family: Theme.fontMono
            font.pixelSize: Theme.fontSizeNormal
            font.weight: Font.DemiBold
        }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: entry.clicked()
    }
}

// SidebarEntry.qml
// One line in the sidebar of the settings window: a page, or the header of a
// group that can be expanded.

import QtQuick
import qs

Rectangle {
    id: entry
    property string title
    property string icon
    property bool selected: false
    property bool isGroup: false        // shows an arrow on the right
    property bool expanded: false
    signal clicked()
    readonly property color ink: selected ? Theme.accentText : Theme.text

    height: 44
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
            font.pixelSize: Theme.fontSizeXL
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

    // ---------- Group Arrow ----------
    Text {
        visible: entry.isGroup
        anchors {
            right: parent.right
            rightMargin: 18
            verticalCenter: parent.verticalCenter
        }
        text: "\uf105"
        rotation: entry.expanded ? 90 : 0
        color: entry.ink
        font.family: Theme.fontIcon
        font.pixelSize: Theme.fontSizeLarge

        Behavior on rotation {
            NumberAnimation { duration: Theme.animMed }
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

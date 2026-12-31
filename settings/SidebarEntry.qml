// SidebarEntry.qml
// One page in the sidebar of the settings window.

// ---------- Imports ----------
import QtQuick
import qs
// ---------- Imports ----------

Rectangle {
    // ---------- Properties ----------
    id: entry
    property string title
    property string icon
    property string subtitle
    property bool selected: false
    signal clicked()
    readonly property color ink: selected ? Theme.accentText : Theme.text

    height: 48
    radius: Theme.corner(height / 2)
    color: selected ? Theme.accent : "transparent"
    // ---------- Properties ----------

    // ---------- Color Fade ----------
    Behavior on color {
        ColorAnimation { duration: Theme.animMed }
    }
    // ---------- Color Fade ----------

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

        Column {
            anchors.verticalCenter: parent.verticalCenter
            width: entry.width - 64
            spacing: 1

            Text {
                text: entry.title
                color: entry.ink
                font.family: Theme.fontMono
                font.pixelSize: Theme.fontSizeNormal
                font.weight: Font.DemiBold
            }

            Text {
                visible: text !== ""
                width: parent.width
                elide: Text.ElideRight
                text: entry.subtitle
                color: entry.selected ? Theme.accentText : Theme.textMuted
                font.family: Theme.fontMono
                font.pixelSize: Theme.fontSizeSmall - 1
            }
        }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: entry.clicked()
    }
    // ---------- Icon and Title ----------
}

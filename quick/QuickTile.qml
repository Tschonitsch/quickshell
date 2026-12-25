// QuickTile.qml
// One switch of the quick menu: icon, name and state. Highlighted while "on".

import QtQuick
import qs
import qs.settings.controls

Rectangle {
    id: tile
    property string icon
    property string label
    property string note
    property bool on: false
    signal clicked()

    height: 64
    radius: Theme.corner(20)
    color: on ? Theme.accent : mouse.containsMouse ? Theme.surfaceHi : Theme.surface
    opacity: enabled ? 1 : 0.5

    Behavior on color {
        ColorAnimation { duration: Theme.animMed }
    }

    // ---------- Icon ----------
    SettingsText {
        id: symbol
        x: 14
        width: 24
        anchors.verticalCenter: parent.verticalCenter
        horizontalAlignment: Text.AlignHCenter
        text: tile.icon
        color: tile.on ? Theme.accentText : Theme.accent
        font.pixelSize: 18
    }

    // ---------- Name and State ----------
    Column {
        anchors {
            left: symbol.right
            leftMargin: 12
            right: parent.right
            rightMargin: 10
            verticalCenter: parent.verticalCenter
        }
        spacing: 2

        SettingsText {
            width: parent.width
            elide: Text.ElideRight
            text: tile.label
            color: tile.on ? Theme.accentText : Theme.text
            font.weight: Font.DemiBold
        }

        SettingsText {
            width: parent.width
            elide: Text.ElideRight
            text: tile.note
            color: tile.on ? Theme.accentText : Theme.textMuted
            font.pixelSize: Theme.fontSizeSmall
        }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: tile.clicked()
    }
}

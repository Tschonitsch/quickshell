// ToolButton.qml
// One tool of the ToolsPopout: an icon, optionally with its name.

import QtQuick
import qs
import qs.bar

Rectangle {
    id: button
    property string icon
    property string label
    property bool selected: false
    signal clicked()

    readonly property color ink: selected ? Theme.accentText : Theme.text

    width: label ? row.width + 28 : 44
    height: 36
    radius: Theme.corner(height / 2)
    color: selected ? Theme.accent : Theme.surface

    Behavior on color {
        ColorAnimation { duration: Theme.animMed }
    }

    Row {
        id: row
        anchors.centerIn: parent
        height: parent.height
        spacing: 9

        BarText {
            height: parent.height
            text: button.icon
            color: button.ink
            font.pixelSize: Theme.fontSizeBar + 3
        }

        BarText {
            visible: button.label !== ""
            height: parent.height
            text: button.label
            color: button.ink
            renderType: Text.NativeRendering
            font.pixelSize: Theme.fontSizeNormal
        }
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: button.clicked()
    }
}

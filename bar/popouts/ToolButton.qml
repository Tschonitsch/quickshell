// ToolButton.qml
// One tool of the ToolsPopout: an icon, optionally with its name.

// ---------- Imports ----------
import QtQuick
import qs
import qs.bar
// ---------- Imports ----------

Rectangle {
    // ---------- Properties ----------
    id: button
    property string icon
    property string label
    property bool selected: false
    property color base: Theme.surface          // while the mouse is elsewhere
    property color hoverColor: Theme.hovered(base)
    property color hoverInk: Theme.text
    readonly property alias hovered: mouse.containsMouse
    signal clicked()

    readonly property color ink: selected ? Theme.accentText : hovered ? hoverInk : Theme.text

    width: label ? row.width + 28 : 44
    height: 36
    radius: Theme.corner(height / 2)
    color: selected ? Theme.accent : hovered ? hoverColor : base
    scale: mouse.pressed ? 0.95 : hovered ? 1.08 : 1
    // ---------- Properties ----------

    // ---------- Press Animation ----------
    Behavior on scale {
        NumberAnimation { duration: Theme.animMed; easing.type: Easing.OutCubic }
    }
    // ---------- Press Animation ----------

    // ---------- Background ----------
    Behavior on color {
        ColorAnimation { duration: Theme.animMed }
    }
    // ---------- Background ----------

    // ---------- Icon and Label ----------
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
    // ---------- Icon and Label ----------

    // ---------- Mouse ----------
    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: button.clicked()
    }
    // ---------- Mouse ----------
}

// SettingsButton.qml
// Pill button. "selected" keeps it highlighted, e.g. inside SettingsChoice.
// Under the mouse it gets a little lighter.

// ---------- Imports ----------
import QtQuick
import qs
// ---------- Imports ----------

Rectangle {
    // ---------- Properties ----------
    id: button
    property string text
    property string icon                 // optional, before the text
    property bool selected: false
    property bool glides: false         // a HoverGlide shows the mouse instead
    property string fontFamily: Theme.fontMono
    signal clicked()
    readonly property bool lit: enabled && selected
    readonly property color base: lit ? Theme.accent : Theme.surfaceHi

    width: Math.max(label.implicitWidth + 28, height)
    height: 32
    radius: Theme.corner(height / 2)
    color: enabled && !glides && mouse.containsMouse ? Theme.hovered(base) : base
    opacity: enabled ? 1 : 0.4
    // ---------- Properties ----------

    // ---------- Color Fade ----------
    Behavior on color {
        ColorAnimation { duration: Theme.animMed }
    }
    // ---------- Color Fade ----------

    // ---------- Button Text ----------
    Text {
        id: label
        anchors.centerIn: parent
        text: button.icon ? button.icon + "  " + button.text : button.text
        color: button.lit ? Theme.accentText : Theme.text
        font.family: button.fontFamily
        font.pixelSize: Theme.fontSizeSmall
        font.weight: Font.DemiBold
    }
    // ---------- Button Text ----------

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

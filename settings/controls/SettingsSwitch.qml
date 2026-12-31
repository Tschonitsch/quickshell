// SettingsSwitch.qml
// On/off switch. Shows "checked"; the owner changes the value on toggled().

// ---------- Imports ----------
import QtQuick
import qs
// ---------- Imports ----------

Rectangle {
    // ---------- Properties ----------
    id: control
    property bool checked: false
    signal toggled()

    width: 52
    height: 30
    radius: Theme.corner(height / 2)
    color: checked ? Theme.accent : Theme.surfaceHi
    // ---------- Properties ----------

    // ---------- Color Fade ----------
    Behavior on color {
        ColorAnimation { duration: Theme.animMed }
    }
    // ---------- Color Fade ----------

    // ---------- Knob ----------
    Rectangle {
        width: control.checked ? 22 : 16
        height: width
        radius: Theme.corner(width / 2)
        x: control.checked ? control.width - width - 4 : 7
        anchors.verticalCenter: parent.verticalCenter
        color: control.checked ? Theme.accentText : Theme.textMuted

        Behavior on x {
            NumberAnimation { duration: Theme.animMed; easing.type: Easing.OutCubic }
        }
        Behavior on width {
            NumberAnimation { duration: Theme.animMed; easing.type: Easing.OutCubic }
        }
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: control.toggled()
    }
    // ---------- Knob ----------
}

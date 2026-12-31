// SchemePicker.qml
// Button with the current Matugen scheme. A click opens the list of all schemes
// below it.

// ---------- Imports ----------
import QtQuick
import qs
import qs.settings.controls
// ---------- Imports ----------

Item {
    // ---------- Properties ----------
    id: picker
    // ---------- Properties ----------

    // ---------- Interface ----------
    property var schemes: []
    property string current
    property color background
    property bool open: false
    signal picked(string scheme)

    // "scheme-tonal-spot" is shown as "tonal-spot"
    function label(scheme) {
        return scheme.replace(/^scheme-/, "");
    }

    width: button.width
    height: button.height
    // ---------- Interface ----------

    // ---------- Button ----------
    SettingsButton {
        id: button
        text: picker.label(picker.current) + (picker.open ? " \u25b4" : " \u25be")
        selected: picker.open
        onClicked: picker.open = !picker.open
    }
    // ---------- Button ----------

    // ---------- List ----------
    Rectangle {
        visible: picker.open
        anchors {
            top: button.bottom
            topMargin: 14
            horizontalCenter: button.horizontalCenter
        }
        width: list.width + 16
        height: list.height + 16
        radius: Theme.corner(24)
        color: picker.background

        // Clicks between the entries do not close.
        MouseArea {
            anchors.fill: parent
        }

        Column {
            id: list
            anchors.centerIn: parent
            spacing: 4

            Repeater {
                model: picker.schemes

                SettingsButton {
                    required property string modelData
                    width: 150
                    text: picker.label(modelData)
                    selected: modelData === picker.current
                    onClicked: {
                        picker.open = false;
                        if (modelData !== picker.current)
                            picker.picked(modelData);
                    }
                }
            }
        }
    }
    // ---------- List ----------
}

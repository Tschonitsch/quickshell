// KeybindRow.qml
// One shortcut: what it does on the left, its keys on the right.

// ---------- Imports ----------
import QtQuick
import qs
import qs.settings.controls
// ---------- Imports ----------

Item {
    // ---------- Properties ----------
    id: row
    property string text
    property var keys: []       // names of the keys
    readonly property alias keysWidth: caps.width

    implicitHeight: 34
    // ---------- Properties ----------

    // ---------- Description ----------
    SettingsText {
        anchors {
            left: parent.left
            right: caps.left
            rightMargin: 12
            verticalCenter: parent.verticalCenter
        }
        text: row.text
        elide: Text.ElideRight
    }
    // ---------- Description ----------

    // ---------- Keys ----------
    Row {
        id: caps
        anchors {
            right: parent.right
            verticalCenter: parent.verticalCenter
        }
        spacing: 5

        Repeater {
            model: row.keys

            Rectangle {
                required property string modelData
                width: Math.max(label.implicitWidth + 16, height)
                height: 26
                radius: Theme.corner(8)
                color: Theme.surfaceHi

                SettingsText {
                    id: label
                    anchors.centerIn: parent
                    text: parent.modelData
                    color: Theme.accent
                    font.pixelSize: Theme.fontSizeSmall
                    font.weight: Font.DemiBold
                }
            }
        }
    }
    // ---------- Keys ----------
}

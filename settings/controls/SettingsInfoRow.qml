// SettingsInfoRow.qml
// Read-only line: label and value, optionally with a usage bar below.

// ---------- Imports ----------
import QtQuick
import qs
// ---------- Imports ----------

Column {
    // ---------- Properties ----------
    id: row
    property string icon                 // optional, before the label
    property string label
    property string value
    property real fraction: -1      // 0 to 1, below 0 hides the bar

    width: parent ? parent.width : implicitWidth
    spacing: 6
    // ---------- Properties ----------

    // ---------- Text ----------
    Item {
        width: parent.width
        height: valueText.implicitHeight

        Text {
            id: iconText
            visible: row.icon !== ""
            width: visible ? 24 : 0
            anchors.verticalCenter: labelText.verticalCenter
            text: row.icon
            color: Theme.accent
            font.family: Theme.fontIcon
            font.pixelSize: Theme.fontSizeNormal + 2
        }

        Text {
            id: labelText
            anchors.left: iconText.right
            width: 150
            text: row.label
            textFormat: Text.PlainText
            elide: Text.ElideMiddle
            color: Theme.textMuted
            font.family: Theme.fontMono
            font.pixelSize: Theme.fontSizeNormal
        }

        Text {
            id: valueText
            anchors {
                left: labelText.right
                leftMargin: 12
                right: parent.right
            }
            text: row.value
            textFormat: Text.PlainText
            elide: Text.ElideRight
            color: Theme.text
            font.family: Theme.fontMono
            font.pixelSize: Theme.fontSizeNormal
        }
    }
    // ---------- Text ----------

    // ---------- Usage Bar ----------
    Rectangle {
        visible: row.fraction >= 0
        width: parent.width
        height: 8
        radius: Theme.corner(4)
        color: Theme.surfaceHi

        Rectangle {
            width: Math.max(height, parent.width * Math.min(1, row.fraction))
            height: parent.height
            radius: parent.radius
            color: Theme.accent

            Behavior on width {
                NumberAnimation { duration: 400; easing.type: Easing.OutCubic }
            }
        }
    }
    // ---------- Usage Bar ----------
}

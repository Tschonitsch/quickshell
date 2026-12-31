// SettingsRow.qml
// One setting: label and description on the left, a control on the right.

// ---------- Imports ----------
import QtQuick
import qs
import qs.bar
// ---------- Imports ----------

Item {
    // ---------- Properties ----------
    id: row
    property string icon                 // optional, in a circle on the left
    property string label
    property string description
    default property alias control: slot.data

    width: parent ? parent.width : implicitWidth
    implicitHeight: Math.max(texts.implicitHeight, slot.height, 40)
    // ---------- Properties ----------

    // ---------- Icon ----------
    Rectangle {
        id: badge
        visible: row.icon !== ""
        width: visible ? 36 : 0
        height: 36
        anchors.verticalCenter: parent.verticalCenter
        radius: Theme.corner(height / 2)
        color: Theme.surfaceHi

        CenteredIcon {
            anchors.verticalCenter: parent.verticalCenter
            text: row.icon
            color: Theme.accent
            font.family: Theme.fontIcon
            font.pixelSize: Theme.fontSizeNormal + 5
        }
    }
    // ---------- Icon ----------

    // ---------- Label ----------
    Column {
        id: texts
        anchors {
            left: badge.right
            leftMargin: badge.visible ? 12 : 0
            right: slot.left
            rightMargin: 16
            verticalCenter: parent.verticalCenter
        }
        spacing: 2

        Text {
            width: parent.width
            text: row.label
            elide: Text.ElideRight
            color: Theme.text
            font.family: Theme.fontMono
            font.pixelSize: Theme.fontSizeNormal
        }

        Text {
            width: parent.width
            visible: text !== ""
            text: row.description
            wrapMode: Text.Wrap
            color: Theme.textMuted
            font.family: Theme.fontMono
            font.pixelSize: Theme.fontSizeSmall
        }
    }
    // ---------- Label ----------

    // ---------- Control ----------
    Item {
        id: slot
        anchors {
            right: parent.right
            verticalCenter: parent.verticalCenter
        }
        width: childrenRect.width
        height: childrenRect.height
    }
    // ---------- Control ----------
}

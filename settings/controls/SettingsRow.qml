// SettingsRow.qml
// One setting: label and description on the left, a control on the right.

import QtQuick
import qs

Item {
    id: row
    property string label
    property string description
    default property alias control: slot.data

    width: parent ? parent.width : implicitWidth
    implicitHeight: Math.max(texts.implicitHeight, slot.height, 40)

    // ---------- Label ----------
    Column {
        id: texts
        anchors {
            left: parent.left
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
}

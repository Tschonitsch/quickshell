// ProgramLabel.qml
// Name of a program with a small note below, right of the icon on its bar.

import QtQuick
import qs
import qs.settings.controls

Item {
    id: label
    property string name
    property string note
    property color color: Theme.text
    property color noteColor: Theme.textMuted

    Column {
        anchors.verticalCenter: parent.verticalCenter
        x: label.height + 8
        width: label.width - x - 100    // room for the time on the right
        spacing: 1

        SettingsText {
            width: parent.width
            elide: Text.ElideRight
            text: label.name
            textFormat: Text.PlainText
            color: label.color
            font.weight: Font.Bold
        }

        SettingsText {
            visible: text !== ""
            width: parent.width
            elide: Text.ElideRight
            text: label.note
            color: label.noteColor
            font.pixelSize: Theme.fontSizeSmall
        }
    }
}

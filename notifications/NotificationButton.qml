// NotificationButton.qml
// Pill button on a notification card. Long texts are cut off at "maxWidth".

import QtQuick
import qs

Rectangle {
    id: button
    property string text
    property real maxWidth: 400
    signal clicked()

    width: Math.min(label.implicitWidth + 28, maxWidth)
    height: 32
    radius: Theme.corner(height / 2)
    color: mouse.containsMouse ? Theme.accent : Theme.surfaceHi

    Behavior on color {
        ColorAnimation { duration: Theme.animMed }
    }

    Text {
        id: label
        anchors {
            fill: parent
            leftMargin: 14
            rightMargin: 14
        }
        verticalAlignment: Text.AlignVCenter
        horizontalAlignment: Text.AlignHCenter
        text: button.text
        textFormat: Text.PlainText
        elide: Text.ElideRight
        color: mouse.containsMouse ? Theme.accentText : Theme.text
        font.family: Theme.fontMono
        font.pixelSize: Theme.fontSizeSmall
        font.weight: Font.DemiBold
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: button.clicked()
    }
}

// DashboardCard.qml
// Rounded background of one part of the dashboard. Clicking it opens the
// matching page of the settings; buttons on it keep their own clicks.

import QtQuick
import qs

Rectangle {
    id: card
    signal clicked()
    default property alias content: inner.data
    property int padding: 16

    radius: Theme.corner(20)
    color: mouse.containsMouse ? Qt.tint(Theme.surface, Qt.alpha(Theme.accent, 0.08)) : Theme.surface

    Behavior on color {
        ColorAnimation { duration: Theme.animMed }
    }

    // Below the content, so buttons on the card come first.
    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: card.clicked()
    }

    Item {
        id: inner
        anchors {
            fill: parent
            margins: card.padding
        }
    }
}

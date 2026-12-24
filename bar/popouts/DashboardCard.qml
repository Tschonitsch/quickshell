// DashboardCard.qml
// Rounded background of one part of the dashboard.

import QtQuick
import qs

Rectangle {
    default property alias content: inner.data
    property int padding: 16

    radius: Theme.corner(20)
    color: Theme.surface

    Item {
        id: inner
        anchors {
            fill: parent
            margins: parent.padding
        }
    }
}

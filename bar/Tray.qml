// Tray.qml
// System tray. Left click opens the app, right click its menu.

import QtQuick
import Quickshell
import Quickshell.Services.SystemTray
import Quickshell.Widgets

Row {
    id: tray
    readonly property bool menuOpen: menu.visible
    spacing: 14

    Repeater {
        model: SystemTray.items

        MouseArea {
            id: entry
            required property var modelData
            width: 16
            height: tray.height
            cursorShape: Qt.PointingHandCursor
            acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
            onClicked: event => {
                if (event.button === Qt.MiddleButton)
                    modelData.secondaryActivate();
                else if (event.button === Qt.LeftButton && !modelData.onlyMenu)
                    modelData.activate();
                else if (modelData.hasMenu)
                    menu.openFor(entry, modelData.menu);
            }

            IconImage {
                anchors.centerIn: parent
                implicitSize: 16
                source: entry.modelData.icon
            }
        }
    }

    TrayMenu {
        id: menu
    }
}

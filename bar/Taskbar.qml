// Taskbar.qml
// Open windows of one monitor. Left click focuses, middle click closes, right
// click opens a menu.

import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Widgets
import qs.launcher

Row {
    id: taskbar
    required property ShellScreen screen
    readonly property bool menuOpen: menu.visible
    spacing: 10

    Repeater {
        model: ScriptModel {
            values: ToplevelManager.toplevels.values
                .filter(window => window.screens.includes(taskbar.screen))
        }

        MouseArea {
            id: entry
            required property var modelData
            // The list is mentioned, so the icon is looked up again once it is loaded.
            readonly property string icon: DesktopEntries.applications.values.length > 0
                && DesktopEntries.heuristicLookup(modelData.appId)?.icon || modelData.appId

            width: 17
            height: taskbar.height
            cursorShape: Qt.PointingHandCursor
            acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton
            onClicked: event => {
                if (event.button === Qt.MiddleButton)
                    modelData.close();
                else if (event.button === Qt.RightButton)
                    menu.openFor(entry, modelData);
                else
                    modelData.activate();
            }

            IconImage {
                anchors.centerIn: parent
                implicitSize: 17
                source: IconIndex.source(entry.icon)
                    || Quickshell.iconPath("application-x-executable", true)
            }
        }
    }

    AppMenu {
        id: menu
    }
}

// Taskbar.qml
// Open windows of one monitor. Left click focuses, middle click closes.

import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Widgets
import qs.launcher

Row {
    id: taskbar
    required property ShellScreen screen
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
            acceptedButtons: Qt.LeftButton | Qt.MiddleButton
            onClicked: event => {
                if (event.button === Qt.MiddleButton)
                    modelData.close();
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
}

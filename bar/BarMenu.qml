// BarMenu.qml
// Menu below an icon of the bar. Its entries are stacked below each other, a
// click next to it closes it.

import QtQuick
import Quickshell
import Quickshell.Hyprland
import qs

PopupWindow {
    id: popup
    default property alias content: list.data

    function openAt(item) {
        anchor.item = item;
        visible = true;
    }

    function close() {
        visible = false;
    }

    visible: false
    anchor.edges: Edges.Bottom
    anchor.gravity: Edges.Bottom
    anchor.margins.bottom: -8
    implicitWidth: 240
    implicitHeight: Math.max(1, list.implicitHeight + 16)
    color: "transparent"

    HyprlandFocusGrab {
        windows: [popup]
        active: popup.visible
        onCleared: popup.close()
    }

    Rectangle {
        anchors.fill: parent
        radius: Theme.corner(20)
        color: Theme.surface

        Column {
            id: list
            x: 8
            y: 8
            width: parent.width - 16
        }
    }
}

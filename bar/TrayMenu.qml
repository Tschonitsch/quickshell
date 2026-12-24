// TrayMenu.qml
// Menu of a tray icon in the style of the other popups. Submenus replace the
// content and get a "Back" entry.

import QtQuick
import Quickshell
import Quickshell.Hyprland
import qs

PopupWindow {
    id: popup
    property var path: []       // opened menus, the last one is shown

    function openFor(item, menu) {
        anchor.item = item;
        path = [menu];
        visible = true;
    }

    function close() {
        visible = false;
        path = [];
    }

    visible: false
    anchor.edges: Edges.Bottom
    anchor.gravity: Edges.Bottom
    anchor.margins.bottom: -8
    implicitWidth: 240
    implicitHeight: Math.max(1, list.implicitHeight + 16)
    color: "transparent"

    QsMenuOpener {
        id: opener
        menu: popup.path[popup.path.length - 1] ?? null
    }

    HyprlandFocusGrab {
        windows: [popup]
        active: popup.visible
        onCleared: popup.close()
    }

    // ---------- Entry ----------
    component Entry: Rectangle {
        id: entry
        property string label
        property string mark        // icon on the right
        signal clicked()

        width: list.width
        height: 32
        radius: Theme.corner(14)
        color: mouse.containsMouse && enabled ? Theme.surfaceHi : "transparent"
        opacity: enabled ? 1 : 0.4

        BarText {
            anchors {
                fill: parent
                leftMargin: 12
                rightMargin: 28
            }
            elide: Text.ElideRight
            text: entry.label
            color: Theme.text
        }

        BarText {
            anchors {
                right: parent.right
                rightMargin: 12
                verticalCenter: parent.verticalCenter
            }
            text: entry.mark
        }

        MouseArea {
            id: mouse
            anchors.fill: parent
            hoverEnabled: true
            onClicked: entry.clicked()
        }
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

            Entry {
                visible: popup.path.length > 1
                label: "\uf104  Back"
                onClicked: popup.path = popup.path.slice(0, -1)
            }

            Repeater {
                model: opener.children

                Item {
                    id: row
                    required property var modelData
                    width: list.width
                    height: modelData.isSeparator ? 9 : 32

                    Rectangle {
                        visible: row.modelData.isSeparator
                        anchors.centerIn: parent
                        width: parent.width - 24
                        height: 1
                        color: Theme.border
                    }

                    Entry {
                        visible: !row.modelData.isSeparator
                        enabled: row.modelData.enabled
                        // "_" marks keyboard shortcuts in menu texts.
                        label: row.modelData.text.replace(/_(?=\S)/, "")
                        mark: row.modelData.hasChildren ? "\uf105"
                            : row.modelData.checkState === Qt.Checked ? "\uf00c" : ""
                        onClicked: {
                            if (row.modelData.hasChildren) {
                                popup.path = [...popup.path, row.modelData];
                            } else {
                                row.modelData.triggered();
                                popup.close();
                            }
                        }
                    }
                }
            }
        }
    }
}

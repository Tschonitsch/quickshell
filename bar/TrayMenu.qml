// TrayMenu.qml
// Menu of a tray icon in the style of the other popups. Submenus replace the
// content and get a "Back" entry.

import QtQuick
import Quickshell

BarMenu {
    id: popup
    property var path: []       // opened menus, the last one is shown

    function openFor(item, menu) {
        path = [menu];
        openAt(item);
    }

    onVisibleChanged: {
        if (!visible)
            path = [];
    }

    QsMenuOpener {
        id: opener
        menu: popup.path[popup.path.length - 1] ?? null
    }

    MenuEntry {
        visible: popup.path.length > 1
        label: "\uf104  Back"
        onClicked: popup.path = popup.path.slice(0, -1)
    }

    Repeater {
        model: opener.children

        Item {
            id: row
            required property var modelData
            width: parent ? parent.width : 0
            height: modelData.isSeparator ? 9 : 32

            MenuLine {
                visible: row.modelData.isSeparator
            }

            MenuEntry {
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

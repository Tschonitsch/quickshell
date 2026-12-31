// TrayActions.qml
// Menu of a tray icon, as the program offers it. Submenus replace the content
// and get a "Back" entry.

// ---------- Imports ----------
import QtQuick
import Quickshell
import qs.bar
// ---------- Imports ----------

Column {
    // ---------- Properties ----------
    id: menu
    required property var handle        // menu of the tray item
    property var path: [handle]         // opened menus, the last one is shown
    signal done()       // an entry was chosen
    // ---------- Properties ----------

    // ---------- Opener ----------
    QsMenuOpener {
        id: opener
        menu: menu.path[menu.path.length - 1] ?? null
    }
    // ---------- Opener ----------

    // ---------- Menu Entry ----------
    MenuEntry {
        visible: menu.path.length > 1
        label: "\uf104  Back"
        onClicked: menu.path = menu.path.slice(0, -1)
    }
    // ---------- Menu Entry ----------

    // ---------- Menu Rows ----------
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
                        menu.path = [...menu.path, row.modelData];
                    } else {
                        row.modelData.triggered();
                        menu.done();
                    }
                }
            }
        }
    }
    // ---------- Menu Rows ----------
}

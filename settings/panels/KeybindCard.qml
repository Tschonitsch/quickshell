// KeybindCard.qml
// Card with shortcuts, in two columns if there is enough room.

// ---------- Imports ----------
import QtQuick
import qs.settings.controls
import qs.settings.panels
// ---------- Imports ----------

SettingsCard {
    // ---------- Properties ----------
    id: card
    icon: "\udb80\udf0c"
    property var binds: []      // list of { text, keys }
    // ---------- Properties ----------

    // ---------- Bind Grid ----------
    Grid {
        id: grid
        width: parent.width
        readonly property int columnCount: width >= 820 ? 2 : 1
        columnSpacing: 40
        rowSpacing: 4
        // Read downwards, column by column.
        flow: Grid.TopToBottom
        rows: Math.ceil(card.binds.length / columnCount)

        Repeater {
            model: card.binds

            KeybindRow {
                required property var modelData
                width: (grid.width - (grid.columnCount - 1) * grid.columnSpacing) / grid.columnCount
                text: modelData.text
                keys: modelData.keys
            }
        }
    }
    // ---------- Bind Grid ----------
}

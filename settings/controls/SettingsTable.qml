// SettingsTable.qml
// Sortable list with one selected row. A click on a heading sorts by it.
//
//   columns: [{ key, title, width, right, descending, format }]
//     width       0 takes the remaining space
//     right       align to the right, for numbers
//     descending  largest value first when sorting by it
//     format      row => text, without it the value itself is shown
//   rows: [{ id, muted, ... }], the id has to be unique and stay the same

// ---------- Imports ----------
import QtQuick
import Quickshell
import qs
// ---------- Imports ----------

Item {
    // ---------- Properties ----------
    id: table
    property var columns: []
    property var rows: []
    property string sortKey
    property bool descending: false
    property string selectedId
    property string emptyText: "Nothing found"

    readonly property int rowHeight: 32
    readonly property int headerHeight: 30
    readonly property int sidePadding: 12
    readonly property int gap: 12
    // ---------- Properties ----------

    // ---------- Sorting ----------
    readonly property var sorted: {
        const compare = (a, b) => typeof a === "string" ? a.localeCompare(b) : a - b;
        const direction = descending ? -1 : 1;
        return [...rows].sort((a, b) => direction * compare(a[sortKey], b[sortKey])
            || compare(a.id, b.id));
    }
    readonly property var rowsById: {
        const found = {};
        for (const row of rows)
            found[row.id] = row;
        return found;
    }
    readonly property var selectedRow: rowsById[selectedId] ?? null

    function sortBy(column) {
        descending = sortKey === column.key ? !descending : column.descending ?? false;
        sortKey = column.key;
        list.positionViewAtBeginning();
    }

    // Moves the selection, for the arrow keys.
    function move(step) {
        if (sorted.length === 0)
            return;
        const index = sorted.findIndex(row => row.id === selectedId);
        const next = index < 0 ? 0 : Math.max(0, Math.min(sorted.length - 1, index + step));
        selectedId = sorted[next].id;
        list.positionViewAtIndex(next, ListView.Contain);
    }
    // ---------- Sorting ----------

    // ---------- Column Widths ----------
    readonly property real fillWidth: {
        const fixed = columns.reduce((sum, column) => sum + column.width, 0);
        const flexible = columns.filter(column => column.width === 0).length;
        return Math.max(60, (width - sidePadding * 2 - gap * (columns.length - 1) - fixed)
            / Math.max(1, flexible));
    }
    // ---------- Column Widths ----------

    // ---------- Header ----------
    Row {
        x: table.sidePadding
        height: table.headerHeight
        spacing: table.gap

        Repeater {
            model: table.columns

            SettingsText {
                id: heading
                required property var modelData
                readonly property bool active: table.sortKey === modelData.key
                width: modelData.width || table.fillWidth
                height: table.headerHeight
                verticalAlignment: Text.AlignVCenter
                horizontalAlignment: modelData.right ? Text.AlignRight : Text.AlignLeft
                elide: Text.ElideRight
                text: modelData.title + (active ? (table.descending ? " ↓" : " ↑") : "")
                color: active || headingMouse.containsMouse ? Theme.accent : Theme.textMuted
                font.pixelSize: Theme.fontSizeSmall
                font.weight: Font.Bold

                MouseArea {
                    id: headingMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: table.sortBy(heading.modelData)
                }
            }
        }
    }
    // ---------- Header ----------

    // ---------- Rows ----------
    ListView {
        id: list
        anchors {
            fill: parent
            topMargin: table.headerHeight
        }
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        // Only the ids, so rows are kept while their values change.
        model: ScriptModel {
            values: table.sorted.map(row => row.id)
        }

        delegate: Rectangle {
            id: line
            required property string modelData
            readonly property var entry: table.rowsById[modelData] ?? null
            readonly property bool selected: modelData === table.selectedId
            width: list.width
            height: table.rowHeight
            radius: Theme.corner(height / 2)
            color: selected ? Theme.surfaceHi : mouse.containsMouse ? Theme.hovered(Theme.surface) : "transparent"
            border.width: selected ? 1 : 0
            border.color: Theme.accent

            Row {
                x: table.sidePadding
                height: parent.height
                spacing: table.gap

                Repeater {
                    model: table.columns

                    SettingsText {
                        required property var modelData
                        width: modelData.width || table.fillWidth
                        height: line.height
                        verticalAlignment: Text.AlignVCenter
                        horizontalAlignment: modelData.right ? Text.AlignRight : Text.AlignLeft
                        elide: Text.ElideRight
                        maximumLineCount: 1
                        text: !line.entry ? "" : modelData.format
                            ? modelData.format(line.entry) : String(line.entry[modelData.key])
                        color: line.entry?.muted ? Theme.textMuted : Theme.text
                        font.pixelSize: Theme.fontSizeSmall
                    }
                }
            }

            MouseArea {
                id: mouse
                anchors.fill: parent
                hoverEnabled: true
                onClicked: table.selectedId = line.selected ? "" : line.modelData
            }
        }
    }

    SettingsText {
        anchors.centerIn: list
        visible: list.count === 0
        text: table.emptyText
        color: Theme.textMuted
    }
    // ---------- Rows ----------
}

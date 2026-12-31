// TodoList.qml
// The notes of calcurse, one row each. An open one is dragged by its grip to
// where it belongs: the others make room, and the order is saved as priorities
// when it is let go.

// ---------- Imports ----------
import QtQuick
import qs.calendar
// ---------- Imports ----------

Column {
    // ---------- Properties ----------
    id: list
    readonly property int open: Calcurse.todos.filter(todo => !todo.done).length
    property int from: -1               // dragged row, -1 for none
    property int to: -1                 // where it would land
    property real start: 0              // pointer when it was grabbed
    property real offset: 0             // how far it has been dragged
    // ---------- Properties ----------

    // ---------- Functions ----------
    function release() {
        from = -1;
        to = -1;
        offset = 0;
    }

    function move(pointer) {
        if (from < 0)
            return;
        const row = rows.itemAt(from);
        const last = rows.itemAt(open - 1);
        // Only between the open ones
        offset = Math.max(rows.itemAt(0).y - row.y,
            Math.min(last.y + last.height - row.y - row.height, pointer - start));
        // Behind every row whose middle it has passed
        let place = 0;
        for (let index = 0; index < open; index++) {
            if (index === from)
                continue;
            const other = rows.itemAt(index);
            const middle = other.y + other.height / 2;
            if (index < from ? row.y + offset >= middle : row.y + offset + row.height > middle)
                place++;
        }
        to = place;
    }

    function drop() {
        if (from < 0)
            return;
        const source = from, target = to;
        release();
        if (source === target)
            return;
        const notes = Calcurse.todos.slice(0, open);
        notes.splice(target, 0, ...notes.splice(source, 1));
        Calcurse.reorder(notes);
    }
    // ---------- Functions ----------

    // ---------- Rows ----------
    Repeater {
        id: rows
        model: Calcurse.todos
        onModelChanged: list.release()

        EntryRow {
            id: note
            required property var modelData
            required property int index
            // Rows between the old and the new place move up or down.
            readonly property real shift: {
                if (dragging)
                    return list.offset;
                const dragged = list.from < 0 ? null : rows.itemAt(list.from);
                if (!dragged)
                    return 0;
                const room = dragged.height + list.spacing;
                if (index > list.from && index <= list.to)
                    return -room;
                return index < list.from && index >= list.to ? room : 0;
            }
            width: list.width
            z: dragging ? 1 : 0
            checkable: true
            text: modelData.text
            done: modelData.done
            draggable: !modelData.done && list.open > 1
            dragging: list.from === index
            quiet: list.from >= 0

            transform: Translate {
                y: note.shift

                Behavior on y {
                    enabled: list.from >= 0 && !note.dragging
                    NumberAnimation { duration: 140; easing.type: Easing.OutCubic }
                }
            }

            onGrabbed: pointer => {
                list.start = pointer;
                list.offset = 0;
                list.to = index;
                list.from = index;
            }
            onMoved: pointer => list.move(pointer)
            onDropped: list.drop()
            onCanceled: list.release()
            onToggled: Calcurse.toggleTodo(modelData.hash)
            onEdited: text => Calcurse.edit(modelData.hash, modelData.text, text)
            onRemoved: Calcurse.remove(modelData.hash)
        }
    }
    // ---------- Rows ----------
}

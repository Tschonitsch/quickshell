// Calcurse.qml
// Appointments and notes of calcurse. Read again whenever its files change, so
// the shell and the program in the terminal always show the same.

// ---------- Imports ----------
pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
// ---------- Imports ----------

Singleton {
    // ---------- Properties ----------
    id: store
    // ---------- Properties ----------

    // ---------- State ----------
    property var days: ({})             // "2026-12-24": [{ time, end, text, hash, repeats }]
    property var todos: []              // [{ text, hash, done }], open ones first, by importance
    property string error

    // Entries that stand on several days in a row, by day:
    // { "2026-12-24": [{ text, lane, before, after }] }. An entry keeps its
    // lane, so its line runs straight through the days.
    readonly property var spans: {
        const next = (day, step) => {
            const [year, month, date] = day.split("-").map(Number);
            return key(new Date(year, month - 1, date + step, 12));
        };
        const texts = day => new Set((days[day] ?? []).map(entry => entry.text));
        const found = {};
        for (const day of Object.keys(days).sort()) {
            const earlier = texts(next(day, -1)), later = texts(next(day, 1));
            const list = [...texts(day)].filter(text => earlier.has(text) || later.has(text))
                .map(text => ({
                    text: text,
                    before: earlier.has(text),
                    after: later.has(text),
                    lane: (found[next(day, -1)] ?? []).find(span => span.text === text)?.lane ?? -1
                }));
            // Those that start here take the free lanes.
            for (const span of list) {
                if (span.lane >= 0)
                    continue;
                span.lane = 0;
                while (list.some(other => other !== span && other.lane === span.lane))
                    span.lane++;
            }
            if (list.length > 0)
                found[day] = list;
        }
        return found;
    }

    // Has been read by then
    onErrorChanged: forget.restart()

    Timer {
        id: forget
        interval: 6000
        onTriggered: store.error = ""
    }

    readonly property string script: Quickshell.shellPath("calendar/calcurse.py")
    readonly property string folder: (Quickshell.env("XDG_DATA_HOME") || Quickshell.env("HOME") + "/.local/share")
        + "/calcurse"
    // ---------- State ----------

    // ---------- Access ----------
    function key(date) {
        return Qt.formatDate(date, "yyyy-MM-dd");
    }

    function on(date) {
        return days[key(date)] ?? [];
    }

    function add(date, text) { change(["add", key(date), text]); }
    function addTodo(text) { change(["add-todo", text]); }

    // What was typed: "- Buy milk" is a note to check off, anything else an
    // appointment.
    function addTyped(date, text) {
        const dash = text.match(/^\s*[-*]\s+(.*)/);
        if (dash)
            addTodo(dash[1]);
        else
            add(date, text);
    }

    function toggleTodo(hash) { change(["toggle-todo", hash]); }
    // The open notes in their new order. Shown at once, so nothing jumps back
    // while calcurse.py is still writing.
    function reorder(open) {
        todos = [...open, ...todos.filter(todo => todo.done)];
        change(["reorder", ...open.map(todo => todo.hash)]);
    }

    function remove(hash) { change(["remove", hash]); }
    function edit(hash, old, text) { change(["edit", hash, old, text]); }
    // ---------- Access ----------

    // ---------- Change ----------
    // One after the other, all of them write the same files.
    property var waiting: []

    function change(command) {
        waiting = [...waiting, command];
        next();
    }

    function next() {
        if (writer.running || waiting.length === 0)
            return;
        writer.command = ["python3", script, ...waiting[0]];
        waiting = waiting.slice(1);
        writer.running = true;
    }

    Process {
        id: writer
        stderr: StdioCollector { id: writeErrors }
        onExited: code => {
            store.error = code === 0 ? "" : writeErrors.text.trim() || "Could not save";
            store.read();
            store.next();
        }
    }
    // ---------- Change ----------

    // ---------- Read ----------
    property bool outdated: false       // changed again while reading

    function read() {
        if (reader.running)
            outdated = true;
        else
            reader.running = true;
    }

    Process {
        id: reader
        running: true
        command: ["python3", store.script, "list"]
        stdout: StdioCollector { id: output }
        stderr: StdioCollector { id: readErrors }
        onExited: code => {
            if (code === 0) {
                const data = JSON.parse(output.text);
                store.days = data.days;
                store.todos = data.todos;
            } else {
                store.error = readErrors.text.trim() || "calcurse is not installed";
            }
            if (store.outdated) {
                store.outdated = false;
                store.read();
            }
        }
    }
    // ---------- Read ----------

    // ---------- Files ----------
    // Saving touches a file several times.
    Timer {
        id: settle
        interval: 150
        onTriggered: store.read()
    }

    FileView {
        path: store.folder + "/apts"
        printErrors: false
        watchChanges: true
        onFileChanged: { reload(); settle.restart(); }
    }

    FileView {
        path: store.folder + "/todo"
        printErrors: false
        watchChanges: true
        onFileChanged: { reload(); settle.restart(); }
    }
    // ---------- Files ----------
}

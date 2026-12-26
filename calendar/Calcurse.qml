// Calcurse.qml
// Appointments and notes of calcurse. Read again whenever its files change, so
// the shell and the program in the terminal always show the same.

pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: store

    // ---------- State ----------
    property var days: ({})             // "2026-12-24": [{ time, end, text, hash, repeats }]
    property var todos: []              // [{ text, hash, done }], open ones first
    property string error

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
    function remove(hash) { change(["remove", hash]); }
    function edit(hash, old, text) { change(["edit", hash, old, text]); }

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
}

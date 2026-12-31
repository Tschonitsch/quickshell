// BluetoothActions.qml
// Pairs and connects devices and remembers how that went. Kept apart from the
// rows: a device moves to another list once it is paired.

// ---------- Imports ----------
pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
// ---------- Imports ----------

Singleton {
    // ---------- Properties ----------
    id: actions

    // Device path -> { kind: "pair"|"connect"|"", hint, problem }
    property var states: ({})
    property var processes: ({})
    // ---------- Properties ----------

    // ---------- Functions ----------
    function stateOf(device) {
        return states[device.dbusPath] ?? { kind: "", hint: "", problem: "" };
    }

    function update(path, changes) {
        const next = Object.assign({}, states);
        next[path] = Object.assign({ kind: "", hint: "", problem: "" }, next[path], changes);
        states = next;
    }

    function pair(device) {
        start("pair", device.dbusPath);
    }

    function connect(device) {
        start("connect", device.dbusPath);
    }

    function cancel(device) {
        const process = processes[device.dbusPath];
        if (!process)
            return;
        process.cancelled = true;
        process.running = false;
    }

    // Removes an old message, e.g. before disconnecting or forgetting.
    function clear(device) {
        if (stateOf(device).kind === "")
            update(device.dbusPath, { problem: "" });
    }

    function start(kind, path) {
        if (processes[path])
            return;
        update(path, { kind: kind, hint: "", problem: "" });
        const process = runner.createObject(actions, { kind: kind, path: path });
        processes[path] = process;
        process.running = true;
    }
    // ---------- Functions ----------

    // ---------- Runner ----------
    Component {
        id: runner

        Process {
            id: process
            required property string kind
            required property string path
            property bool cancelled: false
            property bool answered: false

            command: ["python3", Quickshell.shellPath("settings/scripts/bluetooth-connect.py"), kind, path]
            stdout: SplitParser {
                onRead: line => {
                    const space = line.indexOf(" ");
                    const word = space < 0 ? line : line.slice(0, space);
                    const text = space < 0 ? "" : line.slice(space + 1);
                    if (word === "show") {
                        actions.update(process.path, { hint: text });
                        return;
                    }
                    process.answered = true;
                    actions.update(process.path, { kind: "", hint: "", problem: word === "error" ? text : "" });
                }
            }
            stderr: SplitParser {
                onRead: line => console.warn("Bluetooth:", line)
            }
            onExited: {
                delete actions.processes[path];
                if (!answered)
                    actions.update(path, { kind: "", hint: "", problem: cancelled ? ""
                        : kind === "pair" ? "Could not pair" : "Could not connect" });
                destroy();
            }
        }
    }
    // ---------- Runner ----------
}

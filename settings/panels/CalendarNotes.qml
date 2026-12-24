// CalendarNotes.qml
// One note per day, saved shortly after every change to
// ~/.local/share/quickshell/calendar-notes.json. Lives outside of the window, so
// closing it right after typing loses nothing.

pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: store

    // ---------- State ----------
    property var notes: ({})            // "2026-12-24": "text"
    property string error
    // Stays false if an existing file cannot be read, so it is never overwritten.
    property bool ready: false

    readonly property string path: (Quickshell.env("XDG_DATA_HOME") || Quickshell.env("HOME") + "/.local/share")
        + "/quickshell/calendar-notes.json"

    // ---------- Access ----------
    function set(day, text) {
        const changed = Object.assign({}, notes);
        if (text.trim() === "")
            delete changed[day];
        else
            changed[day] = text;
        notes = changed;
        saveDelay.restart();
    }

    // ---------- Save ----------
    function save() {
        saveDelay.stop();
        if (ready)
            file.setText(JSON.stringify(notes, Object.keys(notes).sort(), 2) + "\n");
    }

    Timer {
        id: saveDelay
        interval: 400
        onTriggered: store.save()
    }

    // A config reload right after typing
    Component.onDestruction: {
        if (saveDelay.running) {
            file.blockWrites = true;
            save();
        }
    }

    // ---------- File ----------
    FileView {
        id: file
        path: store.path
        printErrors: false

        onLoaded: {
            if (store.ready)
                return;
            try {
                const saved = JSON.parse(text());
                if (saved === null || typeof saved !== "object" || Array.isArray(saved))
                    throw new Error("unexpected content");
                store.notes = saved;
                store.ready = true;
            } catch (problem) {
                store.error = "Could not read " + store.path;
            }
        }
        onLoadFailed: reason => {
            if (reason === FileViewError.FileNotFound)
                store.ready = true;     // no notes yet
            else
                store.error = "Could not read " + store.path;
        }
        onSaved: store.error = ""
        onSaveFailed: store.error = "Could not save to " + store.path
    }
}

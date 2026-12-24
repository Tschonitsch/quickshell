// ChatStore.qml
// All AI chats, saved to ~/.local/share/quickshell/ai-chats.json. Only the text
// of the chats is stored, on this computer. Claude Code keeps its own copy of the
// chats with Claude, but only for a while.

pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: store

    // ---------- State ----------
    // { id, title, updated (ms), messages: [{ role, content, failed }], session, known },
    // newest first. "session" is the id in Claude Code, "known" the number of messages
    // Claude has there.
    property var chats: []
    property string currentId           // open chat, empty for a new one
    property string error
    // Stays false if an existing file cannot be read, so it is never overwritten.
    property bool ready: false

    readonly property string path: (Quickshell.env("XDG_DATA_HOME") || Quickshell.env("HOME") + "/.local/share")
        + "/quickshell/ai-chats.json"

    // ---------- Access ----------
    function find(id) {
        return chats.find(chat => chat.id === id) ?? null;
    }

    // The first question is the title.
    function titleOf(messages) {
        const question = messages.find(message => message.role === "user")?.content ?? "";
        const line = question.trim().replace(/\s+/g, " ");
        return line.length > 80 ? line.slice(0, 79) + "…" : line || "Chat";
    }

    // Saves the messages of the open chat and moves it to the top.
    function put(messages) {
        if (messages.length === 0)
            return;
        if (currentId === "")
            currentId = Date.now().toString(36);
        const old = find(currentId);
        chats = [{ id: currentId, title: titleOf(messages), updated: Date.now(), messages: messages,
                session: old?.session ?? "", known: old?.known ?? 0 },
            ...chats.filter(chat => chat.id !== currentId)];
        save();
    }

    function setSession(session, known) {
        chats = chats.map(chat => chat.id === currentId
            ? Object.assign({}, chat, { session: session, known: known }) : chat);
        save();
    }

    function select(id) {
        currentId = id;
        save();
    }

    function remove(id) {
        chats = chats.filter(chat => chat.id !== id);
        if (currentId === id)
            currentId = "";
        save();
    }

    // ---------- File ----------
    function save() {
        if (ready)
            file.setText(JSON.stringify({ current: currentId, chats: chats }) + "\n");
    }

    FileView {
        id: file
        path: store.path
        printErrors: false

        onLoaded: {
            if (store.ready)
                return;
            try {
                const saved = JSON.parse(text());
                if (!Array.isArray(saved?.chats))
                    throw new Error("unexpected content");
                store.chats = saved.chats;
                store.currentId = store.find(saved.current) ? saved.current : "";
                store.ready = true;
            } catch (problem) {
                store.error = "Could not read " + store.path;
            }
        }
        onLoadFailed: reason => {
            if (reason === FileViewError.FileNotFound)
                store.ready = true;     // no chats yet
            else
                store.error = "Could not read " + store.path;
        }
        onSaved: store.error = ""
        onSaveFailed: store.error = "Could not save to " + store.path
    }
}

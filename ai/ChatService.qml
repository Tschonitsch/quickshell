// ChatService.qml
// State of the AI chat: models, messages and the running answer. The work is
// done by chat.py, ChatStore.qml saves the chats.

pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import qs.config

Singleton {
    id: root

    // ---------- Settings ----------
    readonly property var efforts: [
        { label: "Low", value: "low" },
        { label: "Medium", value: "medium" },
        { label: "High", value: "high" }
    ]
    readonly property string model: Config.ai.model
    readonly property string modelLabel:
        models.find(entry => entry.id === model)?.label ?? model.replace(/^[a-z]+:/, "")
    readonly property bool isLocal: model.startsWith("ollama:")

    // ---------- State ----------
    property var models: []             // { id, label, group }
    property alias messages: messages   // { role, content, failed }
    property string draft               // text in the input field
    property bool busy: false
    property bool thinking: false
    property bool stopped: false
    property bool failed: false
    property string newSession          // id in Claude Code of the running answer

    ListModel {
        id: messages
    }

    // ---------- Models ----------
    function refreshModels() {
        modelReader.running = true;
    }

    Process {
        id: modelReader
        command: ["python3", Quickshell.shellPath("ai/chat.py"), "models"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    root.models = JSON.parse(text);
                } catch (error) {
                    console.warn("ChatService: cannot read the models: " + error);
                }
            }
        }
    }

    // ---------- Chat ----------
    function send(text) {
        const question = text.trim();
        if (question === "" || busy)
            return false;
        messages.append({ role: "user", content: question, failed: false });

        const history = conversation();
        store();
        // Claude only knows the chat if nobody else answered in between.
        const chat = ChatStore.find(ChatStore.currentId);
        const session = chat?.session && chat.known === history.length - 1 ? chat.session : "";
        messages.append({ role: "assistant", content: "", failed: false });

        pending = "";
        stopped = false;
        thinking = false;
        busy = true;
        answer.request = JSON.stringify({ model: model, effort: Config.ai.effort, messages: history,
            session: session });
        newSession = "";
        failed = false;
        answer.running = true;
        return true;
    }

    // Errors and empty answers are not part of the conversation.
    function conversation() {
        const list = [];
        for (let i = 0; i < messages.count; i++) {
            const message = messages.get(i);
            if (!message.failed && message.content !== "")
                list.push({ role: message.role, content: message.content });
        }
        return list;
    }

    function stop() {
        stopped = true;
        answer.running = false;
    }

    // ---------- Saved Chats ----------
    function currentMessages() {
        const list = [];
        for (let i = 0; i < messages.count; i++) {
            const message = messages.get(i);
            if (message.content !== "")
                list.push({ role: message.role, content: message.content, failed: message.failed });
        }
        return list;
    }

    function store() {
        ChatStore.put(currentMessages());
    }

    function show(chat) {
        messages.clear();
        for (const message of chat?.messages ?? [])
            messages.append({ role: message.role, content: message.content, failed: !!message.failed });
    }

    // An empty id starts a new chat, the old one stays in the list.
    function openChat(id) {
        if (busy)
            return id === ChatStore.currentId;
        if (id !== ChatStore.currentId || id === "") {
            ChatStore.select(id);
            show(ChatStore.find(id));
        }
        return true;
    }

    function deleteChat(id) {
        if (busy)
            return;
        const current = id === ChatStore.currentId;
        const session = ChatStore.find(id)?.session;
        forget(session);
        ChatStore.remove(id);
        if (current)
            messages.clear();
    }

    // Deletes a chat in Claude Code.
    function forget(session) {
        if (session)
            Quickshell.execDetached(["python3", Quickshell.shellPath("ai/chat.py"), "delete", session]);
    }

    function openInTerminal(id) {
        const session = ChatStore.find(id)?.session;
        if (session)
            Quickshell.execDetached(["python3", Quickshell.shellPath("ai/chat.py"), "open", session]);
    }

    // Continue with the last chat after a restart or a config reload.
    function restore() {
        if (ChatStore.ready && messages.count === 0 && !busy)
            show(ChatStore.find(ChatStore.currentId));
    }

    Component.onCompleted: restore()

    Connections {
        target: ChatStore
        function onReadyChanged() {
            root.restore();
        }
    }

    // A config reload ends a running answer, so it is saved while it arrives.
    Timer {
        interval: 1000
        running: root.busy
        repeat: true
        onTriggered: {
            root.flush();
            root.store();
        }
    }

    // ---------- Answer ----------
    // New text is shown in small batches instead of word by word.
    property string pending

    function flush() {
        const last = messages.count - 1;
        if (pending === "" || last < 0)
            return;
        messages.setProperty(last, "content", messages.get(last).content + pending);
        pending = "";
    }

    function fail(text) {
        flush();
        const last = messages.count - 1;
        // Keep what has already arrived and add the error below.
        if (messages.get(last).content === "")
            messages.remove(last);
        messages.append({ role: "assistant", content: text, failed: true });
    }

    Timer {
        id: batch
        interval: 60
        onTriggered: root.flush()
    }

    Process {
        id: answer
        property string request
        command: ["python3", Quickshell.shellPath("ai/chat.py"), "chat"]
        stdinEnabled: true
        onStarted: write(request + "\n")
        stdout: SplitParser {
            onRead: line => {
                const entry = JSON.parse(line);
                if (entry.type === "text") {
                    root.thinking = false;
                    root.pending += entry.text;
                    if (!batch.running)
                        batch.start();
                } else if (entry.type === "thinking") {
                    root.thinking = true;
                } else if (entry.type === "session") {
                    root.newSession = entry.text;
                } else if (entry.type === "error") {
                    root.failed = true;
                    root.fail(entry.text);
                }
            }
        }
        // The last lines can arrive after the exit.
        onExited: finish.start()
    }

    Timer {
        id: finish
        interval: 50
        onTriggered: {
            root.flush();
            const last = messages.count - 1;
            if (last >= 0 && messages.get(last).role === "assistant" && messages.get(last).content === "") {
                messages.setProperty(last, "content", root.stopped ? "Stopped." : "No answer.");
                messages.setProperty(last, "failed", true);
            }
            root.store();
            // After half an answer Claude and this chat no longer agree, so the next
            // message starts over with the whole text.
            if (root.newSession !== "") {
                const old = ChatStore.find(ChatStore.currentId)?.session;
                if (old && old !== root.newSession)
                    root.forget(old);
                ChatStore.setSession(root.newSession,
                    root.stopped || root.failed ? -1 : root.conversation().length);
            }
            root.thinking = false;
            root.busy = false;
        }
    }
}

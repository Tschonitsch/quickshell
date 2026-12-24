// ChatService.qml
// State of the AI chat: models, messages and the running answer. The work is
// done by chat.py. The chat is kept until Quickshell restarts, never on disk.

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

        // Errors and empty answers are not part of the conversation.
        const history = [];
        for (let i = 0; i < messages.count; i++) {
            const message = messages.get(i);
            if (!message.failed && message.content !== "")
                history.push({ role: message.role, content: message.content });
        }
        messages.append({ role: "assistant", content: "", failed: false });

        pending = "";
        stopped = false;
        thinking = false;
        busy = true;
        answer.request = JSON.stringify({ model: model, effort: Config.ai.effort, messages: history });
        answer.running = true;
        return true;
    }

    function stop() {
        stopped = true;
        answer.running = false;
    }

    function clear() {
        if (busy)
            return;
        messages.clear();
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
                } else if (entry.type === "error") {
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
            root.thinking = false;
            root.busy = false;
        }
    }
}

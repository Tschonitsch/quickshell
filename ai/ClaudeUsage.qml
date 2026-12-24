// ClaudeUsage.qml
// Plan limits of Claude for the bar and the settings. They come from the /usage
// command of Claude Code, which costs no tokens; no login data is read here.

pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: store

    // ---------- State ----------
    property var limits: []             // { name, percent, resets }
    property string error
    property date updated
    readonly property bool loading: limitReader.running
    readonly property var session: limits.find(limit => limit.name === "5-hour limit") ?? null

    function refresh() {
        limitReader.running = true;
    }

    Timer {
        interval: 5 * 60 * 1000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: store.refresh()
    }

    // ---------- Reading ----------
    Process {
        id: limitReader
        workingDirectory: Quickshell.env("HOME")
        command: ["sh", "-c", 'PATH="$HOME/.local/bin:$PATH"; exec timeout 20 claude -p /usage --output-format json --no-session-persistence < /dev/null']
        stdout: StdioCollector {
            onStreamFinished: {
                const found = [];
                try {
                    // "Current session: 42% used · ... · resets Dec 24, 10pm (Europe/Berlin)"
                    for (const line of JSON.parse(text).result.split("\n")) {
                        const parts = line.match(/^(Current [^:]+): (\d+)% used(.*)$/);
                        if (parts)
                            found.push({
                                name: parts[1] === "Current session" ? "5-hour limit"
                                    : parts[1].replace("Current week", "Weekly limit"),
                                percent: Number(parts[2]),
                                resets: parts[3].match(/resets (.+?)(?: \([^)]*\))?$/)?.[1] ?? ""
                            });
                    }
                } catch (problem) {
                    // handled as an error below
                }
                if (found.length > 0) {
                    store.limits = found;
                    store.updated = new Date();
                }
                store.error = found.length > 0 ? "" : "Claude Code did not report any limits";
            }
        }
    }
}

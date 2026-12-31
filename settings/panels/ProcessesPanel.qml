// ProcessesPanel.qml
// Running processes like in btop: usage on top, below a list that can be
// searched and sorted. The selected process can be closed, killed or paused,
// those of root and other users after a question and with the password.

// ---------- Imports ----------
import QtQuick
import Quickshell
import qs
import qs.settings
import qs.settings.controls
import qs.settings.panels
// ---------- Imports ----------

Column {
    // ---------- Properties ----------
    id: panel
    spacing: 12
    property bool onlyOwn: true
    // ---------- Properties ----------

    // ---------- Store ----------
    ProcessStore {
        id: store
    }
    // ---------- Store ----------

    // ---------- Stats ----------
    SystemStats {
        id: stats
    }
    // ---------- Stats ----------

    // ---------- Usage ----------
    property var cpuHistory: []

    Timer {
        interval: 1000
        running: true
        repeat: true
        onTriggered: panel.cpuHistory = [...panel.cpuHistory, Math.max(0, stats.cpuUsage)].slice(-60)
    }

    SettingsCard {
        id: usage
        icon: "\udb80\udd2a"
        title: "Usage"

        Row {
            width: parent.width
            spacing: 24

            SettingsInfoRow {
                width: (parent.width - parent.spacing) / 2
                icon: "\udb83\udee0"
                label: "CPU"
                value: stats.cpuUsage < 0 ? "–" : Math.round(stats.cpuUsage * 100) + "%"
                    + (stats.cpuTemperature >= 0 ? " · " + Math.round(stats.cpuTemperature) + " °C" : "")
                fraction: Math.max(0, stats.cpuUsage)
            }

            SettingsInfoRow {
                width: (parent.width - parent.spacing) / 2
                icon: "\udb80\udf5b"
                label: "Memory"
                value: Format.bytes(stats.memoryUsed) + " / " + Format.bytes(stats.memoryTotal)
                fraction: stats.memoryTotal > 0 ? stats.memoryUsed / stats.memoryTotal : 0
            }
        }

        SettingsGraph {
            values: panel.cpuHistory
            minimumScale: 0.2
        }
    }
    // ---------- Usage ----------

    // ---------- Filter ----------
    readonly property var shown: {
        const words = field.text.toLowerCase().split(/\s+/).filter(word => word !== "");
        return store.processes.filter(process => {
            if (panel.onlyOwn && !process.own)
                return false;
            const text = [process.name, process.pid, process.user, process.command].join(" ").toLowerCase();
            return words.every(word => text.includes(word));
        });
    }
    // ---------- Filter ----------

    // ---------- List ----------
    Rectangle {
        // ---------- Properties ----------
        width: parent.width
        height: content.height + 32
        radius: Theme.corner(24)
        color: Theme.surface
        // ---------- Properties ----------

        // ---------- Content ----------
        Column {
            // ---------- Properties ----------
            id: content
            x: 16
            y: 16
            width: parent.width - 32
            spacing: 10
            // ---------- Properties ----------

            // ---------- Field ----------
            Item {
                width: parent.width
                height: field.height

                SearchField {
                    id: field
                    anchors {
                        left: parent.left
                        right: owner.left
                        rightMargin: 12
                    }
                    onMoved: step => table.move(step)
                }

                SettingsChoice {
                    id: owner
                    anchors {
                        right: parent.right
                        verticalCenter: parent.verticalCenter
                    }
                    options: [{ label: "Mine", value: true }, { label: "All", value: false }]
                    value: panel.onlyOwn
                    onSelected: value => panel.onlyOwn = value
                }
            }
            // ---------- Field ----------

            // ---------- Table ----------
            SettingsTable {
                id: table
                width: parent.width
                // Fills the window, so the page itself does not have to scroll.
                height: Math.max(260, Window.height - 92 - usage.height - panel.spacing
                    - field.height - actions.height - 52)
                rows: panel.shown
                sortKey: "cpu"
                descending: true
                emptyText: store.processes.length === 0 ? "Loading …" : "Nothing found"
                onSelectedIdChanged: {
                    actions.cancel();
                    store.message = "";
                }
                columns: [
                    { key: "pid", title: "PID", width: 70, right: true },
                    { key: "name", title: "Name", width: 190 },
                    { key: "command", title: "Command", width: 0 },
                    { key: "user", title: "User", width: 80 },
                    { key: "threads", title: "Threads", width: 80, right: true, descending: true },
                    { key: "memory", title: "Memory", width: 90, right: true, descending: true,
                      format: process => Format.bytes(process.memory) },
                    { key: "cpu", title: "CPU", width: 70, right: true, descending: true,
                      format: process => (process.cpu * 100).toFixed(1) + "%" }
                ]
            }
            // ---------- Table ----------

            // ---------- Actions ----------
            SettingsActionBar {
                id: actions
                readonly property var process: table.selectedRow
                readonly property bool usable: process !== null && !process.fixed && !store.busy
                readonly property bool isShell: process?.pid === Quickshell.processId
                readonly property string target: process ? process.name + " (" + process.pid + ")" : ""

                // Asks first if it is not an own process or if there is a warning.
                function send(signalName, label, warning) {
                    const process = actions.process;
                    const text = !process.own
                        ? label + " " + target + " of " + process.user + "? This can end your session or break the system."
                        : warning;
                    if (text === "")
                        store.send(signalName, process);
                    else
                        ask(text, label, () => store.send(signalName, process));
                }

                readonly property string shellWarning:
                    isShell ? "This is Quickshell itself, bar and launcher will be gone." : ""

                // The process ended while its question was still open.
                onProcessChanged: {
                    if (!process)
                        cancel();
                }
                text: store.busy ? "Working …"
                    : store.message !== "" ? store.message
                    : !process ? panel.shown.length + " processes, click one to manage it"
                    : process.fixed ? target + " is part of the system and cannot be closed"
                    : target + (process.own ? "" : " of " + process.user + ", needs the password")
                        + (process.state === "T" ? ", paused" : "")

                SettingsButton {
                    readonly property bool paused: actions.process?.state === "T"
                    // The shell could not resume itself.
                    enabled: actions.usable && !actions.isShell
                    text: paused ? "Resume" : "Pause"
                    onClicked: {
                        if (paused)
                            store.send("CONT", actions.process);
                        else
                            actions.send("STOP", "Pause", "");
                    }
                }

                SettingsButton {
                    enabled: actions.usable
                    text: "Close"
                    onClicked: actions.send("TERM", "Close", actions.shellWarning)
                }

                SettingsButton {
                    enabled: actions.usable
                    text: "Kill"
                    onClicked: actions.send("KILL", "Kill", actions.shellWarning
                        || "Kill " + actions.target + "? Unsaved data will be lost.")
                }
            }
            // ---------- Actions ----------
        }
        // ---------- Content ----------
    }
    // ---------- List ----------
}

// ProcessStore.qml
// Running processes with their CPU and memory usage, and signals to them. For
// processes of root and other users, polkit asks for the password in its own
// window. The password never passes through here.

// ---------- Imports ----------
import QtQuick
import Quickshell
import Quickshell.Io
// ---------- Imports ----------

Scope {
    // ---------- Properties ----------
    id: store

    // [{ id, pid, start, name, command, user, own, fixed, state, cpu, memory, threads, muted }]
    // "fixed" ones are never signalled: systemd itself and threads of the kernel
    property var processes: []
    property string message             // result of the last signal
    readonly property bool busy: sender.running     // also while the password is asked
    // ---------- Properties ----------

    // ---------- Reading ----------
    // CPU times count since the start of a process, so usage is the change
    // between two reads, as a share of all cores.
    property var lastTimes: ({})
    property real lastTotal: -1

    function parse(output) {
        const [head, stats, list] = output.split("\n==\n");
        if (list === undefined)
            return;
        const [cpuLine, pageSize, ownUid, readerPid] = head.split("\n");
        const total = cpuLine.split(/\s+/).slice(1, 9).reduce((sum, time) => sum + Number(time), 0);

        const owners = {};
        for (const line of list.split("\n")) {
            const parts = line.match(/^\s*(\d+)\s+(\d+)\s+(\S+)\s+(.*)$/);
            if (parts)
                owners[parts[1]] = { uid: parts[2], user: parts[3], command: parts[4] };
        }

        const times = {};
        const result = [];
        for (const line of stats.split("\n")) {
            // The name is in brackets and may contain spaces and brackets.
            const parts = line.match(/^(\d+) \((.*)\) (\S) (.*)$/);
            const owner = owners[parts?.[1]];
            if (!owner || parts[1] === readerPid)
                continue;
            const values = parts[4].split(" ").map(Number);
            const id = parts[1] + ":" + values[18];
            times[id] = values[10] + values[11];
            const used = times[id] - (store.lastTimes[id] ?? times[id]);
            const own = owner.uid === ownUid;
            result.push({
                id: id,
                pid: Number(parts[1]),
                start: String(values[18]),
                name: fullName(parts[2], owner.command),
                command: owner.command,
                user: owner.user,
                own: own,
                fixed: ["1", "2"].includes(parts[1]) || values[0] === 2,
                state: parts[3],
                cpu: store.lastTotal >= 0 && total > store.lastTotal
                    ? Math.max(0, used / (total - store.lastTotal)) : 0,
                memory: values[20] * Number(pageSize),
                threads: values[16],
                muted: !own
            });
        }
        store.lastTimes = times;
        store.lastTotal = total;
        store.processes = result;
    }

    // The kernel cuts names after 15 characters, the command has the full one.
    function fullName(name, command) {
        const program = command.split(" ")[0].split("/").pop();
        return name.length === 15 && program.startsWith(name) ? program : name;
    }

    Process {
        id: reader
        running: true
        command: ["sh", "-c", "head -n 1 /proc/stat; getconf PAGESIZE; id -u; echo $$; echo ==; "
            + "cat /proc/[0-9]*/stat 2>/dev/null; echo ==; exec ps -ww -eo pid=,uid=,user:32=,args="]
        environment: ({ LC_ALL: "C.UTF-8" })
        stdout: StdioCollector {
            onStreamFinished: store.parse(text)
        }
    }

    // The first usage is there after a short moment, then every two seconds.
    Timer {
        interval: store.lastTotal < 0 || quick ? 600 : 2000
        property bool quick: true
        running: true
        repeat: true
        onTriggered: {
            if (store.lastTotal >= 0)
                quick = false;
            reader.running = true;
        }
    }
    // ---------- Reading ----------

    // ---------- Signals ----------
    // The number may belong to another process by now, so its start time is
    // compared right before.
    readonly property string signalScript:
        'now=$(sed "s/.*) //" "/proc/$2/stat" 2>/dev/null | cut -d " " -f 20); '
        + '[ "$now" = "$3" ] || { echo "it has already ended" >&2; exit 1; }; kill -s "$1" "$2"'

    // name is TERM, KILL, STOP or CONT
    function send(name, process) {
        if (!process || process.fixed || busy)
            return;
        message = "";
        sender.target = process.name + " (" + process.pid + ")";
        sender.signalName = name;
        // The script is the same for both, so the start time is compared after
        // the password was entered.
        sender.command = [...(process.own ? [] : ["pkexec"]),
            "/bin/sh", "-c", signalScript, "sh", name, String(process.pid), process.start];
        sender.withPassword = !process.own;
        sender.running = true;
    }

    Process {
        id: sender
        property string target
        property string signalName
        property bool withPassword: false
        environment: ({ LC_ALL: "C.UTF-8" })
        stderr: StdioCollector { id: errors }
        onExited: code => {
            const done = ({ TERM: "Asked to close", KILL: "Killed", STOP: "Paused", CONT: "Resumed" })[signalName];
            // 126: the password window was closed, 127: not authorized
            store.message = code === 0 ? done + ": " + target
                : withPassword && (code === 126 || code === 127) ? "Not authorized, nothing was done: " + target
                : "Failed: " + target + ": " + errors.text.trim();
            reader.running = true;
        }
    }
    // ---------- Signals ----------
}

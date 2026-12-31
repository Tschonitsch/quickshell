// ProcessStats.qml
// Running processes with their current load, read from /proc every two seconds.
// "cpu" is the share of the whole processor (0 to 1), "memory" is in bytes.

// ---------- Imports ----------
import QtQuick
import Quickshell
import Quickshell.Io
// ---------- Imports ----------

Scope {
    // ---------- Properties ----------
    id: root
    property var processes: []          // [{ pid, name, cpu, memory }]

    // Kernel counters: ticks of the whole processor and of every process
    property real lastTotal: -1
    property var lastTicks: ({})
    // ---------- Properties ----------

    // ---------- Parse ----------
    function parse(output) {
        const lines = output.split("\n");
        const pageSize = Number(lines[0]);
        const total = lines[1].split(/\s+/).slice(1, 9).reduce((sum, time) => sum + Number(time), 0);
        const ticks = {};
        const found = [];
        for (const line of lines.slice(2)) {
            // The name is in brackets and may contain spaces and brackets.
            const end = line.lastIndexOf(")");
            if (end < 0)
                continue;
            const start = line.indexOf("(");
            const pid = line.slice(0, start).trim();
            // From field 3 on: state, ..., 14 utime, 15 stime, ..., 24 rss
            const fields = line.slice(end + 2).split(" ");
            ticks[pid] = Number(fields[11]) + Number(fields[12]);
            const spent = ticks[pid] - (lastTicks[pid] ?? ticks[pid]);
            found.push({
                pid: pid,
                name: line.slice(start + 1, end),
                cpu: lastTotal >= 0 && total > lastTotal ? Math.max(0, spent) / (total - lastTotal) : 0,
                memory: Number(fields[21]) * pageSize
            });
        }
        lastTotal = total;
        lastTicks = ticks;
        processes = found;
    }
    // ---------- Parse ----------

    // ---------- Reader ----------
    Process {
        id: reader
        running: true
        // Processes may end while they are read, which is harmless.
        command: ["sh", "-c", "getconf PAGESIZE; head -n 1 /proc/stat; cat /proc/[0-9]*/stat 2>/dev/null; true"]
        stdout: StdioCollector {
            onStreamFinished: root.parse(text)
        }
    }
    // ---------- Reader ----------

    // ---------- Sample Timer ----------
    // The first difference comes quickly, then every two seconds.
    Timer {
        interval: root.lastTotal < 0 || root.first ? 500 : 2000
        running: true
        repeat: true
        onTriggered: {
            root.first = false;
            reader.running = true;
        }
    }
    // ---------- Sample Timer ----------
    // ---------- Properties ----------
    property bool first: true
    // ---------- Properties ----------
}

// ScreenTime.qml
// Counts how long each program was in front, per day, and knows how long the
// computer was on today. Only the window with the
// focus counts, and not while the screen is locked or nobody is there. Kept on
// this computer only.

// ---------- Imports ----------
pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import qs.hypr
// ---------- Imports ----------

Singleton {
    // ---------- Properties ----------
    id: store
    // ---------- Properties ----------

    // ---------- State ----------
    property var days: ({})             // "2026-12-25" -> { appId: { name, seconds } }
    property var openSince: ({})        // appId -> start of its process in ms
    readonly property int keptDays: 7     // today and the six days before

    readonly property var window: ToplevelManager.activeToplevel
    readonly property string appId: window?.appId ?? ""
    readonly property bool away: idle.isIdle

    function dayKey(date) {
        return Qt.formatDate(date, "yyyy-MM-dd");
    }

    // Programs of today, the longest first
    readonly property string today: dayKey(clock.date)
    readonly property var programs: Object.entries(days[today] ?? {})
        .map(([id, entry]) => ({ id: id, name: entry.name, seconds: entry.seconds }))
        .sort((a, b) => b.seconds - a.seconds)
    readonly property real total: programs.reduce((sum, entry) => sum + entry.seconds, 0)

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }
    // ---------- State ----------

    // ---------- Computer ----------
    // Every start since midnight counts, not only the last one. Standby is part of it.
    property var boots: []              // { from, to } in ms, "to" is 0 while it runs
    readonly property real runningSince: boots.find(boot => boot.to === 0)?.from ?? 0
    readonly property real uptime: runningSince > 0
        ? Math.max(0, Math.max(Date.now(), clock.date.getTime()) - runningSince) / 1000 : 0
    readonly property real computerOn: {
        const midnight = new Date(clock.date).setHours(0, 0, 0, 0);
        const now = Math.max(Date.now(), clock.date.getTime());
        return boots.reduce((sum, boot) =>
            sum + Math.max(0, (boot.to || now) - Math.max(midnight, boot.from)), 0) / 1000;
    }

    Process {
        id: bootReader
        command: ["journalctl", "--list-boots", "--output", "json", "--no-pager"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    store.boots = JSON.parse(text).map(boot => ({
                        from: boot.first_entry / 1000,
                        to: boot.index === 0 ? 0 : boot.last_entry / 1000
                    }));
                } catch (problem) {
                    console.warn("Screen time: cannot read when the computer was started");
                }
            }
        }
    }
    // ---------- Computer ----------

    // ---------- Names ----------
    // Games of Steam have no desktop entry of that name, but a good title.
    function nameOf(id, title) {
        if (/^steam_app_/.test(id) && title)
            return title;
        const short = id.split(".").pop();
        return DesktopEntries.heuristicLookup(id)?.name || short.charAt(0).toUpperCase() + short.slice(1);
    }
    // ---------- Names ----------

    // ---------- Counting ----------
    property string countedId           // program that is being counted
    property string countedName
    property real countedFrom: 0        // ms since 1970

    // Adds the time since the last call to the program that was in front.
    function count() {
        const now = Date.now();
        const seconds = (now - countedFrom) / 1000;
        // Much more than the timer allows: the computer was asleep.
        if (countedId !== "" && seconds > 0 && seconds < 90) {
            const key = dayKey(new Date(now));
            const day = Object.assign({}, days[key]);
            day[countedId] = { name: countedName, seconds: (day[countedId]?.seconds ?? 0) + seconds };
            const all = Object.assign({}, days, { [key]: day });
            const oldest = dayKey(new Date(new Date(now).setDate(new Date(now).getDate() - keptDays + 1)));
            for (const old of Object.keys(all).filter(other => other < oldest))
                delete all[old];
            days = all;
            file.setText(JSON.stringify(all) + "\n");
        }
        countedId = away ? "" : appId;
        countedName = countedId === "" ? "" : nameOf(countedId, window?.title);
        countedFrom = now;
    }

    onAppIdChanged: count()
    onAwayChanged: count()

    // The lock screen is a process of its own, so it is looked for.
    Timer {
        interval: 60000
        running: true
        repeat: true
        onTriggered: lockCheck.running = true
    }

    Process {
        id: lockCheck
        command: ["pgrep", "-f", "^[^ ]*quickshell .*--path [^ ]*/lock\\.qml"]
        onExited: code => {
            if (code === 0)
                store.countedId = "";
            store.count();
        }
    }

    // Videos keep it counting. A controller is no input, so games do as well.
    IdleMonitor {
        id: idle
        enabled: !GameMode.active
        timeout: 180
        respectInhibitors: true
    }
    // ---------- Counting ----------

    // ---------- File ----------
    FileView {
        id: file
        path: Quickshell.statePath("screen-time.json")
        blockLoading: true
        printErrors: false
    }

    Component.onCompleted: {
        try {
            days = JSON.parse(file.text());
        } catch (problem) {
            // first start
        }
        count();
    }
    Component.onDestruction: count()
    // ---------- File ----------

    // ---------- Open Since ----------
    function refresh() {
        count();
        windowReader.running = true;
        bootReader.running = true;
    }

    Process {
        id: windowReader
        command: ["sh", "-c", "hyprctl clients -j && echo == && ps -eo pid=,etimes="]
        stdout: StdioCollector {
            onStreamFinished: {
                const [clients, processes] = text.split("\n==\n");
                if (!processes)
                    return;
                const ages = new Map(processes.trim().split("\n").map(line => line.trim().split(/\s+/).map(Number)));
                const found = {};
                for (const client of JSON.parse(clients)) {
                    const start = Date.now() - (ages.get(client.pid) ?? 0) * 1000;
                    found[client.class] = Math.min(found[client.class] ?? start, start);
                }
                store.openSince = found;
            }
        }
    }
    // ---------- Open Since ----------
}

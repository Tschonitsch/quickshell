// DisplayStore.qml
// Monitors of Hyprland and the changes that are not applied yet.
//
// apply() only tries the changes out. Without keep() they go back by themselves,
// so a picture that cannot be seen is never permanent. Only keep() writes them to
// monitors.lua (see displays.py). A singleton, so the countdown goes on when the
// settings window is closed.

// ---------- Imports ----------
pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
// ---------- Imports ----------

Singleton {
    // ---------- Properties ----------
    id: root

    property var monitors: []           // as Hyprland reports them
    property var draft: ({})            // name: { mode, x, y, scale, transform, disabled }
    property string error
    property int secondsLeft: 0         // above 0 while changes are tried out
    readonly property bool trying: secondsLeft > 0
    readonly property bool busy: runner.running
    property var before: null           // values to go back to
    property var saved: null            // changes that keep() writes

    readonly property bool changed: Object.keys(changes()).length > 0
    readonly property bool overlapping: monitors.some(entry =>
        !draft[entry.name]?.disabled && overlaps(entry.name, draft[entry.name]))
    readonly property int activeCount: monitors.filter(entry => !draft[entry.name]?.disabled).length
    // ---------- Properties ----------

    // ---------- Reading ----------
    function refresh() {
        reader.running = true;
    }

    function shortMode(mode) {
        return mode.replace("Hz", "").replace(/\.?0+$/, "");
    }

    function valuesOf(entry) {
        const mode = entry.width > 0
            ? entry.width + "x" + entry.height + "@" + entry.refreshRate.toFixed(2)
            : entry.availableModes[0] ?? "1920x1080@60.00";
        return {
            mode: shortMode(mode),
            x: entry.x,
            y: entry.y,
            scale: entry.scale > 0 ? entry.scale : 1,
            transform: entry.transform,
            disabled: entry.disabled
        };
    }

    function reset() {
        const values = {};
        for (const entry of monitors)
            values[entry.name] = valuesOf(entry);
        draft = values;
    }

    // Best mode first, every one only once
    function modesOf(entry) {
        const modes = [...new Set((entry?.availableModes ?? []).map(shortMode))];
        const parts = mode => mode.split(/[x@]/).map(Number);
        return modes.sort((a, b) => {
            const first = parts(a), second = parts(b);
            return second[0] * second[1] - first[0] * first[1] || second[0] - first[0] || second[2] - first[2];
        });
    }

    Process {
        id: reader
        running: true
        command: ["hyprctl", "monitors", "all", "-j"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const found = JSON.parse(text).sort((a, b) => a.name.localeCompare(b.name));
                    const edited = root.changed && !root.trying;
                    const known = root.draft;
                    root.monitors = found;
                    const values = {};
                    for (const entry of found)
                        values[entry.name] = edited && known[entry.name] ? known[entry.name] : root.valuesOf(entry);
                    root.draft = values;
                } catch (problem) {
                    root.error = "Hyprland did not report any displays";
                }
            }
        }
    }

    Connections {
        target: Hyprland
        function onRawEvent(event) {
            if (["monitoradded", "monitorremoved", "configreloaded"].includes(event.name))
                later.restart();
        }
    }

    Timer {
        id: later
        interval: 400
        onTriggered: root.refresh()
    }
    // ---------- Reading ----------

    // ---------- Geometry ----------
    // Size on the desktop, after rotation and scale
    function sizeOf(values) {
        const [width, height] = values.mode.split(/[x@]/).map(Number);
        const turned = values.transform % 2 === 1;
        return Qt.size(Math.round((turned ? height : width) / values.scale),
            Math.round((turned ? width : height) / values.scale));
    }

    function others(name) {
        return monitors.filter(entry => entry.name !== name && draft[entry.name] && !draft[entry.name].disabled)
            .map(entry => {
                const values = draft[entry.name];
                const size = sizeOf(values);
                return { x: values.x, y: values.y, right: values.x + size.width, bottom: values.y + size.height };
            });
    }

    function overlaps(name, values) {
        if (!values)
            return false;
        const size = sizeOf(values);
        return others(name).some(other => values.x < other.right && values.x + size.width > other.x
            && values.y < other.bottom && values.y + size.height > other.y);
    }

    // Whether the mouse can get to another monitor
    function touches(name, values) {
        const size = sizeOf(values);
        return others(name).some(other => {
            const wide = Math.min(values.x + size.width, other.right) - Math.max(values.x, other.x);
            const high = Math.min(values.y + size.height, other.bottom) - Math.max(values.y, other.y);
            return wide === 0 && high > 0 || high === 0 && wide > 0;
        });
    }

    // Closest place next to the other monitors. Edges closer than "reach" are
    // aligned.
    function placed(name, values, reach) {
        const size = sizeOf(values);
        const rest = others(name);
        if (rest.length === 0)
            return Object.assign({}, values, { x: 0, y: 0 });
        const snap = (value, edges) => edges.reduce((best, edge) =>
            Math.abs(edge - value) <= reach && Math.abs(edge - value) < Math.abs(best - value) || best === null
                && Math.abs(edge - value) <= reach ? edge : best, null) ?? value;
        const clamp = (value, low, high) => Math.max(low, Math.min(high, value));
        let best = null;
        for (const other of rest) {
            // At least a bit of the edges has to touch, for the mouse to get across
            const x = clamp(snap(values.x, [other.x, other.right - size.width]),
                other.x - size.width + 100, other.right - 100);
            const y = clamp(snap(values.y, [other.y, other.bottom - size.height]),
                other.y - size.height + 100, other.bottom - 100);
            for (const spot of [[other.x - size.width, y], [other.right, y], [x, other.y - size.height], [x, other.bottom]]) {
                const next = Object.assign({}, values, { x: Math.round(spot[0]), y: Math.round(spot[1]) });
                const distance = Math.hypot(spot[0] - values.x, spot[1] - values.y);
                if (!overlaps(name, next) && (best === null || distance < best.distance))
                    best = { values: next, distance: distance };
            }
        }
        return best?.values ?? values;
    }

    // Hyprland only takes scales that give whole pixels, in steps of 1/120.
    function scalesOf(values) {
        const [width, height] = values.mode.split(/[x@]/).map(Number);
        const scales = [];
        for (let step = 60; step <= 360; step++) {
            if (width * 120 % step === 0 && height * 120 % step === 0)
                scales.push(step / 120);
        }
        return scales;
    }
    // ---------- Geometry ----------

    // ---------- Changing ----------
    function change(name, values) {
        if (trying || !draft[name])
            return;
        let next = Object.assign({}, draft[name], values);
        if (values.mode !== undefined && !scalesOf(next).some(scale => Math.abs(scale - next.scale) < 0.001))
            next.scale = 1;
        // A new size may no longer fit or leave a gap. A typed position stays.
        const typed = values.x !== undefined || values.y !== undefined;
        if (!typed && !next.disabled
                && (overlaps(name, next) || touches(name, draft[name]) && !touches(name, next)))
            next = placed(name, next, 0);
        error = "";
        draft = Object.assign({}, draft, { [name]: next });
    }

    function drop(name, x, y) {
        change(name, placed(name, Object.assign({}, draft[name], { x: x, y: y }), 120));
    }

    // Only what differs from now, written as in monitors.lua
    function changes() {
        const result = {};
        for (const entry of monitors) {
            const now = valuesOf(entry);
            const next = draft[entry.name];
            if (!next)
                continue;
            const lines = {};
            if (next.disabled !== now.disabled)
                lines.disabled = next.disabled;
            if (!next.disabled) {
                if (next.mode !== now.mode)
                    lines.mode = next.mode;
                if (next.x !== now.x || next.y !== now.y)
                    lines.position = next.x + "x" + next.y;
                if (Math.abs(next.scale - now.scale) > 0.001)
                    lines.scale = next.scale;
                if (next.transform !== now.transform)
                    lines.transform = next.transform;
            }
            if (Object.keys(lines).length > 0)
                result[entry.name] = lines;
        }
        return result;
    }

    function complete(values) {
        return {
            mode: values.mode,
            position: values.x + "x" + values.y,
            scale: values.scale,
            transform: values.transform,
            disabled: values.disabled
        };
    }
    // ---------- Changing ----------

    // ---------- Applying ----------
    function apply() {
        const lines = changes();
        if (trying || busy || overlapping || activeCount === 0 || Object.keys(lines).length === 0)
            return;
        const next = {};
        const old = {};
        for (const name of Object.keys(lines)) {
            next[name] = complete(draft[name]);
            old[name] = complete(valuesOf(monitors.find(entry => entry.name === name)));
        }
        saved = lines;
        before = old;
        error = "";
        secondsLeft = 15;
        run("lua", next);
    }

    function goBack() {
        secondsLeft = 0;
        run("lua", before);
    }

    function keep() {
        secondsLeft = 0;
        run("save", saved);
    }

    Timer {
        interval: 1000
        running: root.trying
        repeat: true
        onTriggered: {
            if (root.secondsLeft === 1)
                root.goBack();
            else
                root.secondsLeft--;
        }
    }
    // ---------- Applying ----------

    // ---------- Commands ----------
    function run(action, values) {
        // Going back must not wait for anything.
        runner.running = false;
        runner.command = ["bash", "-c",
            'set -e; out=$(python3 "$1" "$2" "$3" 2>&1) || { echo "$out"; exit 1; }; [ "$2" = save ] && exit 0; '
            + 'answer=$(hyprctl eval "$out"); [ "$answer" = ok ] || { echo "$answer"; exit 1; }',
            "displays", Quickshell.shellPath("settings/panels/displays.py"), action, JSON.stringify(values)];
        runner.running = true;
    }

    Process {
        id: runner
        stdout: StdioCollector {
            onStreamFinished: {
                if (text.trim() !== "")
                    root.error = text.trim().split("\n").pop();
            }
        }
        onExited: later.restart()
    }
    // ---------- Commands ----------
}

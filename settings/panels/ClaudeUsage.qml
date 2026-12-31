// ClaudeUsage.qml
// Plan limits of Claude for the bar and the settings. They come from the /usage
// command of Claude Code, which costs no tokens; no login data is read here.
// When a limit starts over, a critical notification tells so. The extra usage
// credit is not in that answer, but Claude Code saves it in ~/.claude.json.

// ---------- Imports ----------
pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
// ---------- Imports ----------

Singleton {
    // ---------- Properties ----------
    id: store
    // ---------- Properties ----------

    // ---------- State ----------
    property var limits: []             // { name, percent, resets }
    // Pays for usage beyond the limits: { enabled, used, limit, balance, format(amount) }
    // Amounts are numbers, null if unknown; a limit of null means none is set.
    property var credit: null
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
    // ---------- State ----------

    // ---------- Reset ----------
    // The last values are saved, so a reset is also noticed after a restart.
    FileView {
        id: last
        path: Quickshell.statePath("claude-limits.json")
        blockLoading: true
        printErrors: false
    }

    // Less used than before with another end: the limit has started over. One that
    // is not listed is not in use.
    function checkResets(found) {
        let before = [];
        try {
            before = JSON.parse(last.text());
        } catch (problem) {
            // first start
        }
        const current = name => found.find(limit => limit.name === name) ?? { percent: 0, resets: "" };
        const names = before.filter(old => current(old.name).percent < old.percent
            && current(old.name).resets !== old.resets).map(old => old.name);
        last.setText(JSON.stringify(found) + "\n");
        if (names.length > 0)
            Quickshell.execDetached(["notify-send", "--urgency=critical", "--app-name=Claude",
                "--icon=claude-desktop", "Claude is ready again",
                names.map(name => name.replace(" (all models)", "") + " was reset, "
                    + current(name).percent + "% used").join("\n")]);
    }
    // ---------- Reset ----------

    // ---------- Extra Credit ----------
    function parseCredit(text) {
        const saved = JSON.parse(text).cachedUsageUtilization?.utilization;
        const extra = saved?.extra_usage;
        if (!extra)
            return null;
        const digits = extra.decimal_places ?? 2;
        const sign = { USD: "$", EUR: "€", GBP: "£" }[extra.currency] ?? (extra.currency ?? "") + " ";
        const left = saved.spend?.balance;
        return {
            enabled: extra.is_enabled === true,
            used: (extra.used_credits ?? 0) / 10 ** digits,
            limit: extra.monthly_limit === null || extra.monthly_limit === undefined
                ? null : extra.monthly_limit / 10 ** digits,
            balance: typeof left?.amount_minor === "number" ? left.amount_minor / 10 ** (left.exponent ?? 2) : null,
            format: amount => sign + amount.toFixed(digits)
        };
    }

    FileView {
        id: savedUsage
        path: Quickshell.env("HOME") + "/.claude.json"
        printErrors: false
        onLoaded: {
            try {
                store.credit = store.parseCredit(text());
            } catch (problem) {
                // being written right now, the next time works again
            }
        }
    }
    // ---------- Extra Credit ----------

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
                    store.checkResets(found);
                    store.limits = found;
                    store.updated = new Date();
                }
                savedUsage.reload();
                store.error = found.length > 0 ? "" : "Claude Code did not report any limits";
            }
        }
    }
    // ---------- Reading ----------
}

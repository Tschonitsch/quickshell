// LockOut.qml
// The lockout of the system after too many wrong passwords (pam_faillock): how
// long it lasts and how to end it with the root password. The limits come from
// /etc/security/faillock.conf.

// ---------- Imports ----------
import QtQuick
import Quickshell
import Quickshell.Io
// ---------- Imports ----------

Scope {
    // ---------- Properties ----------
    id: lockout
    signal ended()                      // root password was right
    signal refused(string reason)

    readonly property string user: Quickshell.env("USER") ?? ""
    // ---------- Properties ----------

    // ---------- State ----------
    property int failures: 0            // wrong passwords that count
    property real until: 0              // in ms, 0 for not locked, Infinity for never
    property real now: Date.now()
    readonly property bool active: until > now
    readonly property int secondsLeft: active && isFinite(until) ? Math.ceil((until - now) / 1000) : 0

    // "9:42", or empty when it does not end by itself
    readonly property string timeLeft: secondsLeft > 0
        ? Math.floor(secondsLeft / 60) + ":" + String(secondsLeft % 60).padStart(2, "0") : ""

    // The system never locks root. So after a few wrong root passwords only
    // waiting helps, until the lockout is over.
    readonly property int maxRootTries: 3
    property int rootTries: 0
    readonly property bool rootAllowed: active && rootTries < maxRootTries

    onActiveChanged: {
        if (!active)
            rootTries = 0;
    }

    function refresh() {
        reader.running = true;
    }

    Component.onCompleted: refresh()

    Timer {
        interval: 500
        repeat: true
        running: lockout.until > 0
        onTriggered: {
            lockout.now = Date.now();
            if (!lockout.active)
                lockout.until = 0;
        }
    }
    // ---------- State ----------

    // ---------- Reading ----------
    Process {
        id: reader
        environment: ({ LC_ALL: "C" })
        command: ["sh", "-c", 'cat /etc/security/faillock.conf 2>/dev/null; echo ==; faillock --user "$1"', "sh", lockout.user]
        stdout: StdioCollector {
            onStreamFinished: lockout.read(text)
        }
    }

    // The same rule as in pam_faillock
    function read(text) {
        const [conf, records = ""] = text.split("\n==\n");
        const setting = (name, fallback) => {
            const found = conf.match(new RegExp("^\\s*" + name + "\\s*=\\s*(\\w+)", "m"));
            return !found ? fallback : found[1] === "never" ? 0 : Number(found[1]);
        };
        const deny = setting("deny", 3);
        const interval = setting("fail_interval", 900) * 1000;
        const pause = setting("unlock_time", 600) * 1000;

        // "2026-12-26 01:20:33 TTY   /dev/tty1   V", V for valid
        const times = records.split("\n")
            .map(line => line.match(/^(\d+)-(\d+)-(\d+) (\d+):(\d+):(\d+) .*\bV\s*$/))
            .filter(part => part)
            .map(part => new Date(part[1], part[2] - 1, part[3], part[4], part[5], part[6]).getTime());
        const latest = Math.max(0, ...times);
        const count = times.filter(time => latest - time < interval).length;

        now = Date.now();
        failures = count;
        until = deny === 0 || count < deny ? 0 : pause === 0 ? Infinity : latest + pause;
    }
    // ---------- Reading ----------

    // ---------- Root Password ----------
    // su asks for it and then only clears the wrong passwords of this user. It
    // gets the password through stdin, so it is in no list of processes.
    readonly property bool checking: root.running

    function submitRoot(password) {
        if (!rootAllowed || checking || password === "")
            return;
        root.password = password;
        root.running = true;
    }

    Process {
        id: root
        property string password: ""
        stdinEnabled: true
        environment: ({ LC_ALL: "C" })
        command: ["timeout", "20", "su", "root", "-c", "faillock --user '" + lockout.user.replace(/[^\w.-]/g, "") + "' --reset"]
        onStarted: {
            write(password + "\n");
            password = "";
        }
        onExited: exitCode => {
            if (exitCode === 0) {
                lockout.until = 0;
                lockout.ended();
            } else {
                lockout.refused("Wrong root password");
                lockout.rootTries++;    // the last one replaces that message
            }
            lockout.refresh();
        }
    }
    // ---------- Root Password ----------
}

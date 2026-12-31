// ServiceStore.qml
// Services of systemd, either those of the system or of the user, with actions
// and their log. Changes to system services are authorized by polkit, which
// asks for the password in its own window.

// ---------- Imports ----------
import QtQuick
import Quickshell
import Quickshell.Io
// ---------- Imports ----------

Scope {
    // ---------- Properties ----------
    id: store
    property string scope: "system"     // or "user"

    // [{ id, name, active, sub, startup, description, muted }]
    property var services: []
    property string error
    property string message             // result of the last action
    readonly property bool busy: runner.running
    // ---------- Properties ----------

    // ---------- On Scope Changed ----------
    onScopeChanged: {
        services = [];
        error = "";
        message = "";
        closeLog();
        refresh();
    }
    // ---------- On Scope Changed ----------

    // ---------- Reading ----------
    // Loaded services know their state, the files also contain those that were
    // never started and tell whether a service starts by itself.
    property bool again: false

    function refresh() {
        if (reader.running) {
            again = true;
            return;
        }
        reader.readScope = scope;
        reader.running = true;
    }

    function parse(output) {
        const [units, files] = output.split("\n==\n").map(part => JSON.parse(part));
        const found = {};
        for (const file of files) {
            // Templates like name@.service cannot be started, aliases are
            // listed under their real name.
            if (file.unit_file.endsWith("@.service") || file.state === "alias")
                continue;
            found[file.unit_file] = describe(file.unit_file, "inactive", "dead", file.state, "");
        }
        for (const unit of units) {
            if (unit.load === "not-found")
                continue;
            found[unit.unit] = describe(unit.unit, unit.active, unit.sub,
                found[unit.unit]?.startup ?? "", unit.description);
        }
        services = Object.values(found);
        error = "";
    }

    function describe(unit, active, sub, startup, description) {
        return {
            id: unit,
            name: unit.replace(/\.service$/, ""),
            active: active,
            sub: sub,
            startup: startup,
            description: description,
            muted: active === "inactive"
        };
    }

    Process {
        id: reader
        property string readScope
        command: ["sh", "-c", 'systemctl "$1" list-units --type=service --all --output=json --no-pager && echo && echo == '
            + '&& systemctl "$1" list-unit-files --type=service --output=json --no-pager', "sh", "--" + readScope]
        stdout: StdioCollector { id: listOutput }
        stderr: StdioCollector { id: listErrors }
        onExited: code => {
            if (readScope === store.scope) {
                try {
                    if (code !== 0)
                        throw new Error(listErrors.text.trim());
                    store.parse(listOutput.text);
                } catch (problem) {
                    store.error = "Cannot read the services: " + problem.message;
                }
            }
            if (store.again || readScope !== store.scope) {
                store.again = false;
                Qt.callLater(store.refresh);
            }
        }
    }

    Timer {
        interval: 4000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: store.refresh()
    }
    // ---------- Reading ----------

    // ---------- Actions ----------
    // verb is start, stop, restart, enable or disable
    function run(verb, service) {
        if (!service || busy)
            return;
        message = "";
        runner.summary = verb + " " + service.name;
        runner.command = ["systemctl", "--" + scope, verb, "--", service.id];
        runner.running = true;
    }

    Process {
        id: runner
        property string summary
        stderr: StdioCollector { id: errors }
        onExited: code => {
            // Enabling reports the created links there too, so only on failure.
            store.message = code === 0 ? "Done: " + summary
                : "Failed: " + summary + ": " + errors.text.trim().split("\n")[0];
            store.refresh();
            if (store.logUnit !== "")
                logReader.running = true;
        }
    }
    // ---------- Actions ----------

    // ---------- Log ----------
    property string logUnit             // empty while no log is open
    property string log

    function openLog(service) {
        log = "Loading …";
        logUnit = service.id;
        logReader.running = false;
        logReader.running = true;
    }

    function closeLog() {
        logUnit = "";
        log = "";
    }

    Process {
        id: logReader
        // The user manager has its own option for units.
        command: ["journalctl", "--" + store.scope,
            store.scope === "user" ? "--user-unit" : "--unit", store.logUnit,
            "--lines", "200", "--no-pager", "--output", "short-iso", "--quiet"]
        stdout: StdioCollector {
            onStreamFinished: {
                if (store.logUnit !== "")
                    store.log = text.trim() || "No entries";
            }
        }
    }
    // ---------- Log ----------
}

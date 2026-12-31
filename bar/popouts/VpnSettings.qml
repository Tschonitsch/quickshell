// VpnSettings.qml
// Settings of Mullvad VPN, read and changed with its command line program.
// Nothing is shown here, see VpnPopout.qml.

// ---------- Imports ----------
import QtQuick
import Quickshell.Io
// ---------- Imports ----------

Item {
    // ---------- Properties ----------
    id: root
    visible: false
    // ---------- Properties ----------

    // ---------- Values ----------
    property bool known: false          // false until the first answer
    property bool autoConnect: false
    property bool killSwitch: false
    property bool localNetwork: false
    property bool multihop: false
    property bool quantum: false
    property bool daita: false
    property bool customDns: false
    property var blocked: []            // e.g. ["ads", "malware"]
    property string country: "any"
    property string city: "any"
    // [{ label, value, cities: [{ label, value }] }]
    property var countries: []
    signal changed()                    // after every command

    readonly property var blockable: ["ads", "trackers", "malware", "adult content", "gambling", "social media"]
    // ---------- Values ----------

    // ---------- Change ----------
    // One command after the other, "arguments" as for mullvad itself.
    property var queue: []

    function run(...parts) {
        queue = [...queue, parts];
        next();
    }

    function next() {
        if (writer.running)
            return;
        if (queue.length === 0) {
            reader.running = true;
            changed();
            return;
        }
        const parts = queue[0];
        queue = queue.slice(1);
        writer.command = ["mullvad", ...parts];
        writer.running = true;
    }

    function setLocation(country, city = "any") {
        run("relay", "set", "location", country, ...(city === "any" ? [] : [city]));
    }

    // All blocked kinds have to be given every time.
    function setBlocked(kind, on) {
        blocked = on ? [...blocked, kind] : blocked.filter(other => other !== kind);
        run("dns", "set", "default", ...blocked.map(name => "--block-" + name.replace(" ", "-")));
    }

    Process {
        id: writer
        onExited: root.next()
    }
    // ---------- Change ----------

    // ---------- Read ----------
    Process {
        id: reader
        running: true
        command: ["sh", "-c", "for part in auto-connect lockdown-mode lan relay tunnel dns; do mullvad $part get; done"]
        stdout: StdioCollector {
            onStreamFinished: root.parse(text)
        }
    }

    function parse(text) {
        const value = name => text.match(new RegExp("^\\s*" + name + ":\\s*(.+?)\\s*$", "mi"))?.[1] ?? "";
        const on = name => /^(on|yes|true|enabled|allow)\b/.test(value(name));
        known = value("Autoconnect") !== "";
        autoConnect = on("Autoconnect");
        killSwitch = on("Block traffic when the VPN is disconnected");
        localNetwork = on("Local network sharing setting");
        multihop = on("Multihop state");
        quantum = on("Quantum resistance");
        daita = on("DAITA");
        customDns = on("Custom DNS");
        blocked = blockable.filter(kind => on("Block " + kind));

        // "country de" or "city fra, de", a single server also has its name
        const words = value("Location").replace(/\b[a-z]{2}-[a-z]{3}-\S+/g, "").split(/[\s,()]+/);
        country = words.find(word => /^[a-z]{2}$/.test(word)) ?? "any";
        city = words.find(word => /^[a-z]{3}$/.test(word) && word !== "any") ?? "any";
    }
    // ---------- Read ----------

    // ---------- Locations ----------
    Process {
        running: true
        command: ["mullvad", "relay", "list"]
        stdout: StdioCollector {
            onStreamFinished: {
                const found = [];
                for (const line of text.split("\n")) {
                    const place = line.match(/^(\t?)(\S.*) \(([a-z]{2,3})\)/);
                    if (!place)
                        continue;
                    const entry = { label: place[2], value: place[3], cities: [] };
                    if (place[1] === "")
                        found.push(entry);
                    else
                        found[found.length - 1]?.cities.push(entry);
                }
                root.countries = found;
            }
        }
    }
    // ---------- Locations ----------
}

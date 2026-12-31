// NetworkStats.qml
// Network state from ip, /sys and /etc/resolv.conf. Only runs while an
// instance exists. The only packets sent are pings to the own router; no
// external service is contacted.

// ---------- Imports ----------
import QtQuick
import Quickshell
import Quickshell.Io
// ---------- Imports ----------

Scope {
    // ---------- Properties ----------
    id: root
    // ---------- Properties ----------

    // ---------- Interfaces ----------
    // [{ name, up, wifi, virtual, vpn, mac, ipv4, ipv6 }]
    property var interfaces: []
    property string activeName: ""      // carries the default route
    property string gateway: ""
    property var dnsServers: []
    readonly property var active:
        interfaces.find(entry => entry.name === activeName) ?? null
    readonly property var vpn: interfaces.find(entry => entry.vpn && entry.up) ?? null
    // ---------- Interfaces ----------

    // ---------- Link ----------
    property int linkSpeed: -1          // Mbit/s, wired only
    property string wifiName: ""
    property int wifiSignal: -1         // percent
    property real latency: -1           // ms to the router
    // ---------- Link ----------

    // ---------- Traffic ----------
    readonly property int historyLength: 60
    property real downloadRate: 0       // bytes per second
    property real uploadRate: 0
    property real downloadTotal: -1     // bytes since boot
    property real uploadTotal: -1
    property var downloadHistory: []
    property var uploadHistory: []
    // ---------- Traffic ----------

    // ---------- Read Interfaces ----------
    function parseInterfaces(output) {
        // One line of JSON each: addresses, IPv4 default routes, wireless names
        const [addresses, routes, wireless] = output.split("\n");
        const wirelessNames = (wireless ?? "").split(" ");

        root.interfaces = JSON.parse(addresses)
            .filter(entry => entry.link_type !== "loopback")
            .map(entry => {
                const kind = entry.linkinfo?.info_kind ?? "";
                const usable = family => entry.addr_info.filter(address =>
                    address.family === family && address.scope === "global" && !address.deprecated);
                const vpn = kind === "wireguard" || kind === "tun";
                return {
                    name: entry.ifname,
                    // Tunnels report UNKNOWN instead of UP.
                    up: entry.operstate === "UP" || (vpn && entry.flags.includes("UP")),
                    wifi: wirelessNames.includes(entry.ifname),
                    virtual: kind !== "",
                    vpn: vpn,
                    mac: entry.address ?? "",
                    ipv4: usable("inet")[0]?.local ?? "",
                    ipv6: usable("inet6")[0]?.local ?? ""
                };
            });

        const best = JSON.parse(routes || "[]")
            .sort((a, b) => (a.metric ?? 0) - (b.metric ?? 0))[0];
        root.activeName = best?.dev ?? "";
        root.gateway = best?.gateway ?? "";
    }

    Process {
        id: reader
        running: true
        command: ["sh", "-c", `
            ip -j -d address
            ip -j route show default
            for folder in /sys/class/net/*/wireless; do
                [ -d "$folder" ] && basename "$(dirname "$folder")"
            done | paste -sd " "`]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    root.parseInterfaces(text);
                } catch (error) {
                    console.warn("Network: cannot parse ip output: " + error);
                }
                root.updateDetails();
            }
        }
    }

    function updateDetails() {
        root.dnsServers = (resolvFile.read().match(/^nameserver\s+\S+/gm) ?? [])
            .map(line => line.split(/\s+/)[1]);
        root.linkSpeed = root.active && !root.active.wifi ? speedFile.number() : -1;

        if (root.active?.wifi) {
            wifiReader.running = true;
        } else {
            root.wifiName = "";
            root.wifiSignal = -1;
        }

        if (root.gateway !== "")
            ping.running = true;
        else
            root.latency = -1;
    }

    Timer {
        interval: 5000
        running: true
        repeat: true
        onTriggered: reader.running = true
    }
    // ---------- Read Interfaces ----------

    // ---------- Wi-Fi ----------
    // Name and signal only; "--rescan no" uses what NetworkManager knows.
    Process {
        id: wifiReader
        command: ["nmcli", "--terse", "--fields", "ACTIVE,SIGNAL,SSID",
                  "device", "wifi", "list", "--rescan", "no"]
        environment: ({ LC_ALL: "C" })
        stdout: StdioCollector {
            onStreamFinished: {
                const match = text.match(/^yes:(\d+):(.*)$/m);
                root.wifiSignal = match ? Number(match[1]) : -1;
                root.wifiName = match ? match[2].replace(/\\(.)/g, "$1") : "";
            }
        }
    }
    // ---------- Wi-Fi ----------

    // ---------- Router Latency ----------
    Process {
        id: ping
        command: ["ping", "-n", "-c", "1", "-W", "1", root.gateway]
        environment: ({ LC_ALL: "C" })
        stdout: StdioCollector {
            onStreamFinished: {
                const match = text.match(/time=([\d.]+)/);
                root.latency = match ? Number(match[1]) : -1;
            }
        }
    }
    // ---------- Router Latency ----------

    // ---------- Files ----------
    readonly property string folder: activeName !== "" ? "/sys/class/net/" + activeName : ""
    StatFile { id: resolvFile; path: "/etc/resolv.conf" }
    StatFile { id: speedFile; path: root.folder ? root.folder + "/speed" : "" }
    StatFile { id: receivedFile; path: root.folder ? root.folder + "/statistics/rx_bytes" : "" }
    StatFile { id: sentFile; path: root.folder ? root.folder + "/statistics/tx_bytes" : "" }
    // ---------- Files ----------

    // ---------- Measure Traffic ----------
    property real lastTime: 0

    onActiveNameChanged: {
        root.lastTime = 0;
        root.downloadHistory = [];
        root.uploadHistory = [];
        root.downloadRate = 0;
        root.uploadRate = 0;
    }

    function measure() {
        const received = receivedFile.number();
        const sent = sentFile.number();
        const now = Date.now();
        if (received >= 0 && sent >= 0 && root.lastTime > 0) {
            const seconds = (now - root.lastTime) / 1000;
            root.downloadRate = Math.max(0, received - root.downloadTotal) / seconds;
            root.uploadRate = Math.max(0, sent - root.uploadTotal) / seconds;
            root.downloadHistory =
                [...root.downloadHistory, root.downloadRate].slice(-root.historyLength);
            root.uploadHistory =
                [...root.uploadHistory, root.uploadRate].slice(-root.historyLength);
        }
        root.downloadTotal = received;
        root.uploadTotal = sent;
        root.lastTime = received >= 0 ? now : 0;
    }

    Timer {
        interval: 1000
        running: root.activeName !== ""
        repeat: true
        triggeredOnStart: true
        onTriggered: root.measure()
    }
    // ---------- Measure Traffic ----------
}

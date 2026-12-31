// NetworkPopout.qml
// Details of the active connection. The addresses and the ping to the router
// are only read while this popout is open.

// ---------- Imports ----------
import QtQuick
import qs
import qs.bar.popouts
import qs.settings.panels
// ---------- Imports ----------

PopoutPage {
    // ---------- Properties ----------
    id: page
    property var wired: null
    property var wifi: null
    property var network: null          // connected Wi-Fi network

    readonly property var device: wired ?? wifi
    readonly property var details:
        stats.interfaces.find(entry => entry.name === device?.name) ?? null
    readonly property int signalPercent: network ? Math.round(network.signalStrength * 100) : -1
    // ---------- Properties ----------

    // ---------- Quality and Speed ----------
    function quality(percent) {
        return percent >= 75 ? "Excellent" : percent >= 50 ? "Good" : percent >= 30 ? "Fair" : "Weak";
    }

    function speed(megabits) {
        return megabits >= 1000 ? megabits / 1000 + " Gbit/s" : megabits + " Mbit/s";
    }
    // ---------- Quality and Speed ----------

    // ---------- Stats ----------
    NetworkStats {
        id: stats
    }
    // ---------- Stats ----------

    // ---------- Properties ----------
    icon: wired ? "\udb80\ude00" : wifi ? "\udb82\udd28" : "\udb82\udd2d"
    title: wired ? "Ethernet" : wifi ? network?.name ?? "Wi-Fi" : "Not connected"
    // ---------- Properties ----------

    // ---------- Popout Row: Signal ----------
    PopoutRow {
        label: "Signal"
        value: !page.wired && page.signalPercent >= 0
            ? page.quality(page.signalPercent) + " · " + page.signalPercent + "%" : ""
        valueColor: page.signalPercent < 30 ? Theme.error : Theme.text
    }
    // ---------- Popout Row: Signal ----------

    // ---------- Popout Row: Interface ----------
    PopoutRow {
        label: "Interface"
        value: page.device?.name ?? ""
    }
    // ---------- Popout Row: Interface ----------

    // ---------- Popout Row: Speed ----------
    PopoutRow {
        label: "Speed"
        value: page.wired && stats.activeName === page.wired.name && stats.linkSpeed > 0
            ? page.speed(stats.linkSpeed) : ""
    }
    // ---------- Popout Row: Speed ----------

    // ---------- Popout Row: IP address ----------
    PopoutRow {
        label: "IP address"
        value: page.device ? page.details?.ipv4 || "…" : ""
    }
    // ---------- Popout Row: IP address ----------

    // ---------- Popout Row: Router ----------
    PopoutRow {
        label: "Router"
        value: page.device ? stats.latency >= 0 ? stats.latency.toFixed(1) + " ms" : "…" : ""
    }
    // ---------- Popout Row: Router ----------
}

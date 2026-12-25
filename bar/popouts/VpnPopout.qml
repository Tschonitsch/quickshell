// VpnPopout.qml
// State of Mullvad VPN, how other computers see this one, and the server while
// connected. The kill switch is only read while this popout is open.

import QtQuick
import Quickshell.Io
import qs
import qs.bar.popouts

PopoutPage {
    id: page
    property var answer: null           // see VpnButton.qml

    readonly property string status: answer?.state ?? ""
    readonly property bool connected: status === "connected"
    readonly property var location: answer?.details?.location ?? null
    readonly property var endpoint: answer?.details?.endpoint ?? null
    readonly property var features: answer?.details?.feature_indicators?.filter
        ? answer.details.feature_indicators.filter(name => typeof name === "string") : []
    property string killSwitch

    // "quantum_resistance" or "QuantumResistance" -> "Quantum resistance"
    function readable(name) {
        const text = name.replace(/([a-z])([A-Z])/g, "$1 $2").replace(/_/g, " ").toLowerCase();
        return text.charAt(0).toUpperCase() + text.slice(1);
    }

    title: "Mullvad VPN"
    icon: connected ? "\udb82\udfc4" : "\udb82\udd9c"

    Process {
        running: true
        command: ["mullvad", "lockdown-mode", "get"]
        stdout: StdioCollector {
            onStreamFinished: page.killSwitch = page.readable(text.match(/:\s*(on|off)\s*$/)?.[1] ?? "")
        }
    }

    // ---------- State ----------
    PopoutRow {
        label: "Status"
        value: page.status ? page.readable(page.status) : "Unknown"
        valueColor: page.connected ? Theme.accent : page.status === "error" ? Theme.error : Theme.text
    }

    // ---------- Seen from Outside ----------
    // Without the VPN these are the real ones.
    PopoutRow {
        label: "IP address"
        value: page.location ? page.location.ipv4 ?? page.location.ipv6 ?? "…" : ""
    }

    PopoutRow {
        label: "Location"
        value: [page.location?.city, page.location?.country].filter(part => part).join(", ")
    }

    // ---------- Server ----------
    PopoutRow {
        label: "Server"
        value: page.location?.hostname ?? ""
    }

    PopoutRow {
        label: "Entry server"               // with multihop
        value: page.location?.entry_hostname ?? ""
    }

    PopoutRow {
        label: "Protocol"
        value: page.endpoint ? "WireGuard" + (page.endpoint.protocol ? " · "
            + String(page.endpoint.protocol).toUpperCase() : "") : ""
    }

    // ---------- Protection ----------
    PopoutRow {
        label: "Kill switch"
        value: page.killSwitch
    }

    Repeater {
        model: page.features

        PopoutRow {
            required property var modelData
            label: page.readable(modelData)
            value: "On"
        }
    }
}

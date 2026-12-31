// NetworkPanel.qml
// Connection status, Wi-Fi networks, live traffic, addresses and network devices.

// ---------- Imports ----------
import QtQuick
import qs.settings.controls
import qs.settings.panels
// ---------- Imports ----------

Column {
    // ---------- Properties ----------
    id: panel
    spacing: 12
    // ---------- Properties ----------

    // ---------- Network ----------
    NetworkStats {
        id: network
    }
    // ---------- Network ----------

    // ---------- Formatting ----------
    function formatSpeed(megabits) {
        return megabits >= 1000 ? megabits / 1000 + " Gbit/s" : megabits + " Mbit/s";
    }

    function typeOf(entry) {
        if (entry.vpn)
            return "VPN";
        if (entry.wifi)
            return "Wi-Fi";
        return entry.virtual ? "Virtual" : "Ethernet";
    }
    // ---------- Formatting ----------

    // ---------- Connection ----------
    SettingsCard {
        icon: "\udb80\udf18"
        title: "Connection"

        SettingsInfoRow {
            icon: "\udb80\udefd"
            label: "Status"
            value: network.active
                ? "Connected via " + panel.typeOf(network.active) + " (" + network.activeName + ")"
                : "Not connected"
        }

        SettingsInfoRow {
            visible: network.wifiName !== ""
            icon: "\udb81\udda9"
            label: "Wi-Fi network"
            value: network.wifiName
        }

        SettingsInfoRow {
            visible: network.wifiSignal >= 0
            icon: "\udb81\udca2"
            label: "Signal"
            value: network.wifiSignal + "%"
            fraction: network.wifiSignal / 100
        }

        SettingsInfoRow {
            visible: network.linkSpeed > 0
            icon: "\udb81\udcc5"
            label: "Link speed"
            value: panel.formatSpeed(network.linkSpeed)
        }

        SettingsInfoRow {
            visible: network.gateway !== ""
            icon: "\udb81\udd1b"
            label: "Router latency"
            value: network.latency >= 0 ? network.latency.toFixed(1) + " ms" : "No reply"
        }

        SettingsInfoRow {
            icon: "\udb81\udc99"
            label: "VPN"
            value: network.vpn ? "Active (" + network.vpn.name + ")" : "Not active"
        }
    }
    // ---------- Connection ----------

    // ---------- Wi-Fi ----------
    WifiCard {}
    // ---------- Wi-Fi ----------

    // ---------- Traffic ----------
    SettingsCard {
        visible: network.active !== null
        icon: "\udb81\udce2"
        title: "Traffic"

        SettingsInfoRow {
            icon: "\udb80\uddda"
            label: "Download"
            value: Format.bytes(network.downloadRate) + "/s"
        }

        SettingsGraph {
            values: network.downloadHistory
            slots: network.historyLength
            minimumScale: 100 * 1024
        }

        SettingsInfoRow {
            icon: "\udb81\udd52"
            label: "Upload"
            value: Format.bytes(network.uploadRate) + "/s"
        }

        SettingsGraph {
            values: network.uploadHistory
            slots: network.historyLength
            minimumScale: 100 * 1024
        }

        SettingsInfoRow {
            visible: network.downloadTotal >= 0
            icon: "\udb80\udeda"
            label: "Since boot"
            value: Format.bytes(network.downloadTotal) + " received, "
                + Format.bytes(network.uploadTotal) + " sent"
        }
    }
    // ---------- Traffic ----------

    // ---------- Addresses ----------
    SettingsCard {
        visible: network.active !== null
        icon: "\udb82\ude60"
        title: "Addresses"

        SettingsInfoRow {
            visible: value !== ""
            icon: "\udb82\ude60"
            label: "IPv4"
            value: network.active?.ipv4 ?? ""
        }

        SettingsInfoRow {
            visible: value !== ""
            icon: "\udb83\udc90"
            label: "IPv6"
            value: network.active?.ipv6 ?? ""
        }

        SettingsInfoRow {
            visible: value !== ""
            icon: "\udb84\udc87"
            label: "Router"
            value: network.gateway
        }

        SettingsInfoRow {
            visible: value !== ""
            icon: "\udb80\uddd6"
            label: "DNS"
            value: network.dnsServers.join("\n")
        }

        SettingsInfoRow {
            visible: value !== ""
            icon: "\udb80\ude00"
            label: "MAC"
            value: network.active?.mac ?? ""
        }
    }
    // ---------- Addresses ----------

    // ---------- Devices ----------
    SettingsCard {
        visible: network.interfaces.length > 0
        icon: "\udb83\udfb0"
        title: "Devices"

        Repeater {
            model: network.interfaces

            SettingsInfoRow {
                required property var modelData
                icon: "\udb80\ude00"
                label: modelData.name
                value: panel.typeOf(modelData) + ", " + (modelData.up ? "connected" : "not connected")
            }
        }
    }
    // ---------- Devices ----------
}

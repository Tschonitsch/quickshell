// NetworkPanel.qml
// Connection status, Wi-Fi networks, live traffic, addresses and network devices.

import QtQuick
import qs.settings.controls
import qs.settings.panels

Column {
    id: panel
    spacing: 12

    NetworkStats {
        id: network
    }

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

    // ---------- Connection ----------
    SettingsCard {
        title: "Connection"

        SettingsInfoRow {
            label: "Status"
            value: network.active
                ? "Connected via " + panel.typeOf(network.active) + " (" + network.activeName + ")"
                : "Not connected"
        }

        SettingsInfoRow {
            visible: network.wifiName !== ""
            label: "Wi-Fi network"
            value: network.wifiName
        }

        SettingsInfoRow {
            visible: network.wifiSignal >= 0
            label: "Signal"
            value: network.wifiSignal + "%"
            fraction: network.wifiSignal / 100
        }

        SettingsInfoRow {
            visible: network.linkSpeed > 0
            label: "Link speed"
            value: panel.formatSpeed(network.linkSpeed)
        }

        SettingsInfoRow {
            visible: network.gateway !== ""
            label: "Router latency"
            value: network.latency >= 0 ? network.latency.toFixed(1) + " ms" : "No reply"
        }

        SettingsInfoRow {
            label: "VPN"
            value: network.vpn ? "Active (" + network.vpn.name + ")" : "Not active"
        }
    }

    // ---------- Wi-Fi ----------
    WifiCard {}

    // ---------- Traffic ----------
    SettingsCard {
        visible: network.active !== null
        title: "Traffic"

        SettingsInfoRow {
            label: "Download"
            value: Format.bytes(network.downloadRate) + "/s"
        }

        SettingsGraph {
            values: network.downloadHistory
            slots: network.historyLength
            minimumScale: 100 * 1024
        }

        SettingsInfoRow {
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
            label: "Since boot"
            value: Format.bytes(network.downloadTotal) + " received, "
                + Format.bytes(network.uploadTotal) + " sent"
        }
    }

    // ---------- Addresses ----------
    SettingsCard {
        visible: network.active !== null
        title: "Addresses"

        SettingsInfoRow {
            visible: value !== ""
            label: "IPv4"
            value: network.active?.ipv4 ?? ""
        }

        SettingsInfoRow {
            visible: value !== ""
            label: "IPv6"
            value: network.active?.ipv6 ?? ""
        }

        SettingsInfoRow {
            visible: value !== ""
            label: "Router"
            value: network.gateway
        }

        SettingsInfoRow {
            visible: value !== ""
            label: "DNS"
            value: network.dnsServers.join("\n")
        }

        SettingsInfoRow {
            visible: value !== ""
            label: "MAC"
            value: network.active?.mac ?? ""
        }
    }

    // ---------- Devices ----------
    SettingsCard {
        visible: network.interfaces.length > 0
        title: "Devices"

        Repeater {
            model: network.interfaces

            SettingsInfoRow {
                required property var modelData
                label: modelData.name
                value: panel.typeOf(modelData) + ", " + (modelData.up ? "connected" : "not connected")
            }
        }
    }
}

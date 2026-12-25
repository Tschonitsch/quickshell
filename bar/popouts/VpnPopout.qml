// VpnPopout.qml
// Mullvad VPN without its own app: connect, choose the location and change the
// most used settings. Everything is only read while this popout is open.

import QtQuick
import qs
import qs.bar.popouts
import qs.settings.controls

PopoutPage {
    id: page
    property var answer: null           // see VpnButton.qml
    signal refreshRequested()
    signal appRequested()

    readonly property string status: answer?.state ?? ""
    readonly property bool connected: status === "connected"
    readonly property bool off: status === "disconnected"
    readonly property var location: answer?.details?.location ?? null
    property string tab: "connection"

    function readable(name) {
        return name.charAt(0).toUpperCase() + name.slice(1);
    }

    title: "Mullvad VPN"
    icon: connected ? "\udb82\udfc4" : "\udb82\udd9c"
    width: 380

    VpnSettings {
        id: vpn
        onChanged: page.refreshRequested()
    }

    // Connecting takes a few seconds, so it is followed closely.
    Timer {
        interval: 1000
        running: true
        repeat: true
        onTriggered: page.refreshRequested()
    }

    // ---------- Tabs ----------
    SettingsChoice {
        options: [
            { label: "Connection", value: "connection" },
            { label: "Settings", value: "settings" }
        ]
        value: page.tab
        onSelected: value => page.tab = value
    }

    SettingsText {
        visible: page.status === ""
        text: "Mullvad is not running"
        color: Theme.textMuted
    }

    // ---------- Connection ----------
    Column {
        visible: page.tab === "connection" && page.status !== ""
        width: parent.width
        spacing: 8

        PopoutRow {
            label: "Status"
            value: page.readable(page.status)
            valueColor: page.connected ? Theme.accent : page.status === "error" ? Theme.error : Theme.text
        }

        // How others see this computer. Without the VPN these are the real ones.
        PopoutRow {
            label: "IP address"
            value: page.location ? page.location.ipv4 ?? page.location.ipv6 ?? "…" : ""
        }

        PopoutRow {
            label: "Location"
            value: [page.location?.city, page.location?.country].filter(part => part).join(", ")
        }

        PopoutRow {
            label: "Server"
            value: page.location?.hostname ?? ""
        }

        PopoutRow {
            label: "Entry server"           // with multihop
            value: page.location?.entry_hostname ?? ""
        }

        // ---------- Where To ----------
        SettingsDropdown {
            id: countryList
            label: "Country"
            options: [{ label: "Any country", value: "any" }, ...vpn.countries]
            value: vpn.country
            onSelected: value => vpn.setLocation(value)
            onOpenChanged: {
                if (open)
                    cityList.open = false;
            }
        }

        SettingsDropdown {
            id: cityList
            readonly property var cities:
                vpn.countries.find(entry => entry.value === vpn.country)?.cities ?? []
            visible: cities.length > 1
            label: "City"
            options: [{ label: "Any city", value: "any" }, ...cities]
            value: vpn.city
            onSelected: value => vpn.setLocation(vpn.country, value)
            onOpenChanged: {
                if (open)
                    countryList.open = false;
            }
        }

        Row {
            spacing: 6
            topPadding: 4

            SettingsButton {
                text: page.off ? "Connect" : "Disconnect"
                selected: page.off
                onClicked: vpn.run(page.off ? "connect" : "disconnect")
            }

            SettingsButton {
                visible: page.connected
                text: "Other server"
                onClicked: vpn.run("reconnect")
            }

            SettingsButton {
                text: "Open app"
                onClicked: page.appRequested()
            }
        }
    }

    // ---------- Settings ----------
    Column {
        visible: page.tab === "settings" && vpn.known
        width: parent.width
        spacing: 6

        VpnSwitch {
            label: "Connect at startup"
            checked: vpn.autoConnect
            onToggled: vpn.run("auto-connect", "set", checked ? "off" : "on")
        }

        VpnSwitch {
            label: "Kill switch"
            description: "No internet at all while the VPN is off."
            checked: vpn.killSwitch
            onToggled: vpn.run("lockdown-mode", "set", checked ? "off" : "on")
        }

        VpnSwitch {
            label: "Local network"
            description: "Reach printers and other devices at home."
            checked: vpn.localNetwork
            onToggled: vpn.run("lan", "set", checked ? "block" : "allow")
        }

        VpnSwitch {
            label: "Multihop"
            description: "Through two servers, slower."
            checked: vpn.multihop
            onToggled: vpn.run("relay", "set", "multihop", checked ? "off" : "on")
        }

        VpnSwitch {
            label: "Quantum resistance"
            checked: vpn.quantum
            onToggled: vpn.run("tunnel", "set", "quantum-resistant", checked ? "off" : "on")
        }

        VpnSwitch {
            label: "DAITA"
            description: "Hides traffic patterns, uses more data."
            checked: vpn.daita
            onToggled: vpn.run("tunnel", "set", "daita", checked ? "off" : "on")
        }

        // ---------- Blocking ----------
        SettingsText {
            topPadding: 6
            text: vpn.customDns ? "Own DNS servers are set, so nothing can be blocked." : "Block while connected"
            color: Theme.textMuted
            font.pixelSize: Theme.fontSizeSmall
        }

        Flow {
            visible: !vpn.customDns
            width: parent.width
            spacing: 6

            Repeater {
                model: vpn.blockable

                SettingsButton {
                    required property string modelData
                    text: page.readable(modelData)
                    selected: vpn.blocked.includes(modelData)
                    onClicked: vpn.setBlocked(modelData, !selected)
                }
            }
        }
    }
}

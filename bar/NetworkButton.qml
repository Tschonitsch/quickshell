// NetworkButton.qml
// Kind of the active connection, the ring shows the Wi-Fi signal. Clicking opens the network settings.

// ---------- Imports ----------
import QtQuick
import Quickshell.Networking
import qs
import qs.bar.popouts
// ---------- Imports ----------

BarButton {
    // ---------- Properties ----------
    id: button
    signal settingsRequested()
    readonly property var connected: Networking.devices.values.filter(device => device.connected)
    readonly property var wired: connected.find(device => device.type === DeviceType.Wired) ?? null
    readonly property var wifi: connected.find(device => device.type === DeviceType.Wifi) ?? null
    readonly property var network: wifi?.networks.values.find(entry => entry.connected) ?? null

    symbol: true
    ringFraction: wired ? 1 : network?.signalStrength ?? 0
    status: !wired && network ? Math.round(network.signalStrength * 100) : ""
    text: wired ? "\udb80\ude00" : wifi ? "\udb82\udd28" : "\udb82\udd2d"
    color: wired || wifi ? Theme.accent : Theme.textMuted
    // ---------- Properties ----------
    // ---------- Details ----------
    details: Component {
        NetworkPopout {
            wired: button.wired
            wifi: button.wifi
            network: button.network
        }
    }
    // ---------- Details ----------

    // ---------- On Clicked ----------
    onClicked: settingsRequested()
    // ---------- On Clicked ----------
}

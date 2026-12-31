// WifiCard.qml
// Turns Wi-Fi on and off and lists the networks nearby. Works through
// NetworkManager, which also stores the passwords.

// ---------- Imports ----------
import QtQuick
import Quickshell
import Quickshell.Networking
import qs
import qs.settings.controls
import qs.settings.panels
// ---------- Imports ----------

SettingsCard {
    // ---------- Properties ----------
    id: card
    icon: "\udb81\udda9"
    title: "Wi-Fi"
    // ---------- Properties ----------

    // ---------- State ----------
    readonly property var device:
        Networking.devices.values.find(entry => entry.type === DeviceType.Wifi) ?? null
    readonly property bool powered: Networking.wifiEnabled
    readonly property bool blocked: !Networking.wifiHardwareEnabled
    // Only rough steps of the signal count, so the list does not jump around.
    readonly property var networks: (device?.networks.values ?? [])
        .filter(network => network.name !== "")
        .sort((a, b) => b.connected - a.connected || b.known - a.known
            || Math.round(b.signalStrength * 4) - Math.round(a.signalStrength * 4)
            || a.name.localeCompare(b.name))
    // ---------- State ----------

    // ---------- Search ----------
    // Only while this card exists, because searching slows the connection down.
    property var scanned: null

    function updateScan() {
        const wanted = powered ? device : null;
        if (scanned && scanned !== wanted)
            scanned.scannerEnabled = false;
        if (wanted)
            wanted.scannerEnabled = true;
        scanned = wanted;
    }

    onDeviceChanged: updateScan()
    onPoweredChanged: updateScan()
    Component.onCompleted: updateScan()
    Component.onDestruction: {
        if (scanned)
            scanned.scannerEnabled = false;
    }
    // ---------- Search ----------

    // ---------- Adapter ----------
    SettingsRow {
        icon: "\udb81\udda9"
        label: card.device || !card.powered ? "Wi-Fi" : "No Wi-Fi adapter found"
        description: card.blocked ? "Blocked by the system (rfkill)"
            : !card.powered ? "Off" : card.device ? "On" : ""

        SettingsSwitch {
            enabled: !card.blocked
            checked: card.powered
            onToggled: Networking.wifiEnabled = !card.powered
        }
    }
    // ---------- Adapter ----------

    // ---------- Networks ----------
    Repeater {
        model: ScriptModel {
            values: card.powered ? card.networks : []
        }

        WifiNetworkRow {
            required property var modelData
            network: modelData
        }
    }

    SettingsText {
        visible: card.powered && card.device !== null && card.networks.length === 0
        text: "Searching…"
        color: Theme.textMuted
    }
    // ---------- Networks ----------
}

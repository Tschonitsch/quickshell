// BluetoothPanel.qml
// Turns Bluetooth on and off, manages paired devices and finds new ones.

import QtQuick
import Quickshell
import Quickshell.Bluetooth
import qs
import qs.settings.controls
import qs.settings.panels

Column {
    id: panel
    spacing: 12

    // ---------- State ----------
    readonly property var adapter: Bluetooth.defaultAdapter
    readonly property bool powered: adapter?.enabled ?? false
    readonly property bool blocked: adapter?.state === BluetoothAdapterState.Blocked
    readonly property var paired: Bluetooth.devices.values.filter(device => device.paired)
        .sort((a, b) => b.connected - a.connected || a.name.localeCompare(b.name))
    // Devices without a name are mostly beacons nobody wants to pair.
    readonly property var found: Bluetooth.devices.values
        .filter(device => !device.paired && device.deviceName !== "")
        .sort((a, b) => a.name.localeCompare(b.name))

    // ---------- Search ----------
    // Ends by itself, because searching disturbs the sound of headsets.
    property bool searching: false

    function search(active) {
        if (!adapter || active === searching)
            return;
        searching = active;
        adapter.discovering = active;
    }

    onPoweredChanged: {
        if (!powered)
            searching = false;
    }
    Component.onDestruction: search(false)

    Timer {
        interval: 30 * 1000
        running: panel.searching
        onTriggered: panel.search(false)
    }

    // ---------- Adapter ----------
    SettingsCard {
        title: "Bluetooth"

        SettingsRow {
            label: panel.adapter ? "Bluetooth" : "No Bluetooth adapter found"
            description: panel.blocked ? "Blocked by the system (rfkill)"
                : panel.powered ? "On. Turning it off disconnects all devices." : panel.adapter ? "Off" : ""

            SettingsSwitch {
                visible: panel.adapter !== null
                enabled: !panel.blocked
                checked: panel.powered
                onToggled: panel.adapter.enabled = !panel.powered
            }
        }
    }

    // ---------- Paired Devices ----------
    SettingsCard {
        visible: panel.powered
        title: "My devices"

        Repeater {
            model: ScriptModel {
                values: panel.paired
            }

            BluetoothDeviceRow {
                required property var modelData
                device: modelData
            }
        }

        SettingsText {
            visible: panel.paired.length === 0
            text: "No paired devices"
            color: Theme.textMuted
        }
    }

    // ---------- New Devices ----------
    SettingsCard {
        visible: panel.powered
        title: "New devices"

        SettingsRow {
            label: panel.searching ? "Searching…" : "Find devices"
            description: "Put the device into pairing mode first."

            SettingsButton {
                text: panel.searching ? "Stop" : "Search"
                selected: panel.searching
                onClicked: panel.search(!panel.searching)
            }
        }

        Repeater {
            model: ScriptModel {
                values: panel.found
            }

            BluetoothDeviceRow {
                required property var modelData
                device: modelData
            }
        }
    }
}

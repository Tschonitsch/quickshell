// BluetoothPanel.qml
// Turns Bluetooth on and off, manages paired devices and finds new ones.

// ---------- Imports ----------
import QtQuick
import Quickshell
import Quickshell.Bluetooth
import qs
import qs.settings.controls
import qs.settings.panels
// ---------- Imports ----------

Column {
    // ---------- Properties ----------
    id: panel
    spacing: 12
    // ---------- Properties ----------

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
    // ---------- State ----------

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
    // ---------- Search ----------

    // ---------- Adapter ----------
    SettingsCard {
        icon: "\udb80\udcaf"
        title: "Bluetooth"

        SettingsRow {
            icon: "\udb80\udcaf"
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
    // ---------- Adapter ----------

    // ---------- Paired Devices ----------
    SettingsCard {
        visible: panel.powered
        icon: "\udb83\udfb0"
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
    // ---------- Paired Devices ----------

    // ---------- New Devices ----------
    SettingsCard {
        visible: panel.powered
        icon: "\udb80\udf49"
        title: "New devices"

        SettingsRow {
            icon: "\udb80\udf49"
            label: panel.searching ? "Searching…" : "Find devices"
            description: "Put the device into pairing mode first."

            SettingsButton {
                icon: "\udb80\udf49"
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
    // ---------- New Devices ----------
}

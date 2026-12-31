// BluetoothPopout.qml
// Bluetooth on or off, the paired devices with state and charge, and how this
// computer appears to others.

// ---------- Imports ----------
import QtQuick
import qs
import qs.bar.popouts
import qs.settings.controls
// ---------- Imports ----------

PopoutPage {
    // ---------- Properties ----------
    id: page
    signal settingsRequested()
    property var adapter: null          // BluetoothAdapter
    property var devices: []            // paired ones
    readonly property int maxDevices: 3 // more do not fit below the bar
    readonly property bool powered: adapter?.enabled ?? false
    readonly property int connected: devices.filter(device => device.connected).length
    // Connected ones first
    readonly property var sorted: [...devices].sort((a, b) =>
        b.connected - a.connected || a.name.localeCompare(b.name))

    width: 360
    title: "Bluetooth"
    icon: !powered ? "\udb80\udcb2" : connected > 0 ? "\udb80\udcb1" : "\udb80\udcaf"
    // ---------- Properties ----------

    // ---------- On and Off ----------
    SettingsRow {
        label: !page.adapter ? "No Bluetooth adapter" : page.powered ? "On" : "Off"
        description: !page.powered ? "" : page.connected === 0 ? "No device connected"
            : page.connected + (page.connected === 1 ? " device" : " devices") + " connected"

        SettingsSwitch {
            visible: page.adapter !== null
            checked: page.powered
            onToggled: page.adapter.enabled = !page.powered
        }
    }
    // ---------- On and Off ----------

    // ---------- Devices ----------
    Repeater {
        model: page.powered ? page.sorted.slice(0, page.maxDevices) : []

        BluetoothDeviceCard {
            required property var modelData
            width: page.width
            device: modelData
        }
    }

    SettingsText {
        visible: page.powered && page.devices.length > page.maxDevices
        text: page.devices.length - page.maxDevices + " more in the settings"
        color: Theme.textMuted
        font.pixelSize: Theme.fontSizeSmall
    }
    // ---------- Devices ----------

    // ---------- This Computer ----------
    PopoutRow {
        label: "This computer"
        value: page.powered ? page.adapter.name : ""
    }

    PopoutRow {
        label: "Visible to others"
        value: page.powered ? page.adapter.discoverable ? "Yes" : "No" : ""
    }

    SettingsButton {
        text: "Add a device"
        onClicked: page.settingsRequested()
    }
    // ---------- This Computer ----------
}

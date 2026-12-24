// BluetoothPopout.qml
// Connected Bluetooth devices, with their charge if they report it.

import QtQuick
import qs
import qs.bar.popouts

PopoutPage {
    id: page
    property bool powered: false
    property var devices: []

    title: "Bluetooth"
    icon: !powered ? "\udb80\udcb2" : devices.length > 0 ? "\udb80\udcb1" : "\udb80\udcaf"

    PopoutRow {
        label: "Status"
        value: !page.powered ? "Off" : page.devices.length === 0 ? "No device connected" : ""
    }

    Repeater {
        model: page.devices

        PopoutRow {
            required property var modelData
            readonly property int charge:
                modelData.batteryAvailable ? Math.round(modelData.battery * 100) : -1
            label: modelData.name
            value: charge >= 0 ? charge + "%" : "Connected"
            valueColor: charge >= 0 && charge <= 15 ? Theme.error : Theme.text
        }
    }
}

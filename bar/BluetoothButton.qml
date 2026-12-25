// BluetoothButton.qml
// Bluetooth state and the charge of the connected device, the lowest one if
// there are several. Clicking opens the Bluetooth settings.

import QtQuick
import Quickshell.Bluetooth
import qs
import qs.bar.popouts
import qs.settings.panels

BarButton {
    id: button
    signal settingsRequested()
    readonly property var adapter: Bluetooth.defaultAdapter
    readonly property bool powered: adapter?.enabled ?? false
    readonly property var paired: Bluetooth.devices.values.filter(device => device.paired)
    readonly property var connected: paired.filter(device => device.connected)
    readonly property var charges: connected.map(device => BluetoothInfo.charge(device)).filter(charge => charge >= 0)
    readonly property int charge: powered && charges.length > 0 ? Math.min(...charges) : -1

    text: (!powered ? "\udb80\udcb2" : connected.length > 0 ? "\udb80\udcb1" : "\udb80\udcaf")
        + (charge >= 0 ? " " + charge + "%" : "")
    pixelSize: Theme.fontSizeBar + (charge >= 0 ? 1 : 4)
    color: !powered ? Theme.textMuted : charge >= 0 && charge <= 15 ? Theme.error : Theme.accent
    details: Component {
        BluetoothPopout {
            adapter: button.adapter
            devices: button.paired
            onSettingsRequested: button.settingsRequested()
        }
    }

    onClicked: settingsRequested()
}

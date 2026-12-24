// BluetoothButton.qml
// Bluetooth state and connected devices. Clicking opens the Bluetooth
// settings.

import QtQuick
import Quickshell.Bluetooth
import qs
import qs.bar.popouts

BarButton {
    id: button
    signal settingsRequested()
    readonly property bool powered: Bluetooth.defaultAdapter?.enabled ?? false
    readonly property var devices: Bluetooth.devices.values.filter(device => device.connected)

    text: !powered ? "\udb80\udcb2" : devices.length > 0 ? "\udb80\udcb1" : "\udb80\udcaf"
    color: powered ? Theme.accent : Theme.textMuted
    details: Component {
        BluetoothPopout {
            powered: button.powered
            devices: button.devices
        }
    }

    onClicked: settingsRequested()
}

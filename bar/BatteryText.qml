// BatteryText.qml
// Charge of a laptop battery. Hidden on computers without one.

import QtQuick
import Quickshell.Services.UPower
import qs
import qs.bar.popouts

BarButton {
    id: button
    readonly property var battery: UPower.displayDevice
    readonly property int percent: Math.round((battery?.percentage ?? 0) * 100)
    readonly property var icons: ["\udb80\udc7a", "\udb80\udc7b", "\udb80\udc7c", "\udb80\udc7d",
        "\udb80\udc7e", "\udb80\udc7f", "\udb80\udc80", "\udb80\udc81", "\udb80\udc82", "\udb80\udc79"]
    readonly property string icon: !UPower.onBattery ? "\udb80\udc84"
        : icons[Math.min(9, Math.floor(percent / 10))]

    visible: battery?.isLaptopBattery ?? false
    text: icon + " " + percent + "%"
    pixelSize: Theme.fontSizeBar
    details: Component {
        BatteryPopout {
            battery: button.battery
            icon: button.icon
        }
    }
    color: UPower.onBattery && percent <= 15 ? Theme.error : Theme.accent
}

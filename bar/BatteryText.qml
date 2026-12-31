// BatteryText.qml
// Charge of a laptop battery. Hidden on computers without one. Clicking opens
// the battery settings.

// ---------- Imports ----------
import QtQuick
import Quickshell.Services.UPower
import qs
import qs.bar.popouts
// ---------- Imports ----------

BarButton {
    // ---------- Properties ----------
    id: button
    signal settingsRequested()
    readonly property var battery: PowerPlans.demo ? PowerPlans.demoBattery : UPower.displayDevice
    readonly property bool draining: PowerPlans.demo || UPower.onBattery
    readonly property int percent: Math.round((battery?.percentage ?? 0) * 100)
    readonly property var icons: ["\udb80\udc7a", "\udb80\udc7b", "\udb80\udc7c", "\udb80\udc7d",
        "\udb80\udc7e", "\udb80\udc7f", "\udb80\udc80", "\udb80\udc81", "\udb80\udc82", "\udb80\udc79"]
    readonly property string icon: !draining ? "\udb80\udc84"
        : icons[Math.min(9, Math.floor(percent / 10))]

    visible: battery?.isLaptopBattery ?? false
    symbol: true
    ringFraction: percent / 100
    status: percent
    text: icon
    // ---------- Properties ----------
    // ---------- Details ----------
    details: Component {
        BatteryPopout {
            battery: button.battery
            icon: button.icon
        }
    }
    // ---------- Details ----------
    // ---------- Properties ----------
    color: draining && percent <= 15 ? Theme.error : Theme.accent
    // ---------- Properties ----------

    // ---------- On Clicked ----------
    onClicked: settingsRequested()
    // ---------- On Clicked ----------
}

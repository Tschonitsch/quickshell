// BatteryPopout.qml
// Charge and remaining time of a laptop battery.

import QtQuick
import Quickshell.Services.UPower
import qs.bar.popouts

PopoutPage {
    id: page
    property var battery: null
    readonly property real seconds: UPower.onBattery
        ? battery?.timeToEmpty ?? 0 : battery?.timeToFull ?? 0

    function duration(seconds) {
        const minutes = Math.round(seconds / 60);
        return minutes >= 60 ? Math.floor(minutes / 60) + " h " + minutes % 60 + " min" : minutes + " min";
    }

    title: "Battery"
    icon: "\udb80\udc79"

    PopoutRow {
        label: "Charge"
        value: Math.round((page.battery?.percentage ?? 0) * 100) + "%"
    }

    PopoutRow {
        label: UPower.onBattery ? "Remaining" : "Full in"
        value: page.seconds > 0 ? page.duration(page.seconds) : ""
    }
}

// BatteryInfo.qml
// Icon, name and state of batteries, for the bar and the settings.

// ---------- Imports ----------
pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Services.UPower
// ---------- Imports ----------

Singleton {
    // ---------- Properties ----------
    readonly property int low: 15       // percent
    // ---------- Properties ----------

    // ---------- Kind ----------
    readonly property var kinds: [
        { type: UPowerDeviceType.Battery, icon: "\udb80\udc79", name: "Battery" },
        { type: UPowerDeviceType.Ups, icon: "\udb80\udc79", name: "Power supply" },
        { type: UPowerDeviceType.Mouse, icon: "\udb80\udf7d", name: "Mouse" },
        { type: UPowerDeviceType.Keyboard, icon: "\uf11c", name: "Keyboard" },
        { type: UPowerDeviceType.GamingInput, icon: "\uf11b", name: "Controller" },
        { type: UPowerDeviceType.Phone, icon: "\uf10b", name: "Phone" },
        { type: UPowerDeviceType.Headset, icon: "\uf025", name: "Headset" },
        { type: UPowerDeviceType.Headphones, icon: "\uf025", name: "Headphones" }
    ]

    function kindOf(device) {
        return kinds.find(kind => kind.type === device?.type) ?? { icon: "\udb80\udc79", name: "Device" };
    }
    // ---------- Kind ----------

    // ---------- Values ----------
    function percent(device) {
        return Math.round((device?.percentage ?? 0) * 100);
    }

    function charging(device) {
        return device?.state === UPowerDeviceState.Charging || device?.state === UPowerDeviceState.FullyCharged;
    }

    // Empty if the device does not tell
    function stateName(device) {
        switch (device?.state) {
        case UPowerDeviceState.Charging: return "Charging";
        case UPowerDeviceState.Discharging: return "Discharging";
        case UPowerDeviceState.FullyCharged: return "Fully charged";
        case UPowerDeviceState.PendingCharge: return "Plugged in, not charging";
        default: return "";
        }
    }

    // 5400 -> "1 h 30 min", 50000 -> "14 h", 160000 -> "2 days"
    function duration(seconds) {
        const minutes = Math.round(seconds / 60);
        const hours = Math.round(minutes / 60);
        if (hours >= 36)
            return Math.round(hours / 24) + " days";
        if (hours >= 12)
            return hours + " h";
        return minutes >= 60 ? Math.floor(minutes / 60) + " h " + minutes % 60 + " min" : minutes + " min";
    }
    // ---------- Values ----------
}

// BluetoothInfo.qml
// Icon and kind of Bluetooth devices, for the bar and the settings.

// ---------- Imports ----------
pragma Singleton

import QtQuick
import Quickshell
// ---------- Imports ----------

Singleton {
    // ---------- Properties ----------
    // Parts of the icon names of BlueZ, e.g. "audio-headset" or "input-mouse"
    readonly property var kinds: [
        { part: "audio", icon: "\uf025", name: "Audio" },
        { part: "mouse", icon: "\udb80\udf7d", name: "Mouse" },
        { part: "keyboard", icon: "\uf11c", name: "Keyboard" },
        { part: "gaming", icon: "\uf11b", name: "Controller" },
        { part: "phone", icon: "\uf10b", name: "Phone" },
        { part: "computer", icon: "\uf108", name: "Computer" }
    ]
    // ---------- Properties ----------

    // ---------- Kind Of and Charge ----------
    function kindOf(device) {
        return kinds.find(kind => device.icon.includes(kind.part))
            ?? { icon: "\udb80\udcaf", name: "Device" };
    }

    // Percent, or -1 if the device does not report it
    function charge(device) {
        return device.connected && device.batteryAvailable ? Math.round(device.battery * 100) : -1;
    }
    // ---------- Kind Of and Charge ----------
}

// BatteryPanel.qml
// All batteries of the computer and of connected devices, e.g. the mouse.

// ---------- Imports ----------
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.UPower
import qs
import qs.settings.controls
import qs.settings.panels
// ---------- Imports ----------

Column {
    // ---------- Properties ----------
    id: panel
    spacing: 14

    // Laptop first, then the one that has to be charged next
    property var devices: UPower.devices.values
        .filter(device => device.type !== UPowerDeviceType.LinePower && device.isPresent)
        .sort((a, b) => b.isLaptopBattery - a.isLaptopBattery || a.percentage - b.percentage)
    property var history: ({})          // by native path
    // ---------- Properties ----------

    // ---------- History ----------
    Process {
        id: reader
        running: true
        command: ["python3", Quickshell.shellPath("settings/scripts/battery-history.py")]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    panel.history = JSON.parse(text);
                } catch (problem) {
                    panel.history = ({});
                }
            }
        }
    }

    Timer {
        interval: 300000
        running: true
        repeat: true
        onTriggered: reader.running = true
    }
    // ---------- History ----------

    // ---------- Batteries ----------
    Repeater {
        model: ScriptModel {
            values: panel.devices
        }

        BatteryCard {
            required property var modelData
            device: modelData
            history: panel.history[modelData.nativePath] ?? null
        }
    }

    SettingsCard {
        visible: panel.devices.length === 0
        icon: "\udb80\udc79"
        title: "Batteries"

        SettingsText {
            text: "No battery found. Mice, keyboards and headsets appear here while they are connected."
            width: parent.width
            wrapMode: Text.Wrap
            color: Theme.textMuted
        }
    }
    // ---------- Batteries ----------
}

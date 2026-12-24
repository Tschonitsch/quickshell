// AudioPanel.qml
// Output and input devices: which one is used, volume and mute.

import QtQuick
import Quickshell
import Quickshell.Services.Pipewire
import qs
import qs.settings.controls
import qs.settings.panels

Column {
    id: panel
    spacing: 12

    // ---------- Devices ----------
    // Streams are playing or recording apps, not devices.
    readonly property var devices: Pipewire.nodes.values
        .filter(node => node.audio && !node.isStream)
        .sort((a, b) => a.name < b.name ? -1 : 1)

    // Volumes are only known for tracked nodes.
    PwObjectTracker {
        objects: panel.devices
    }

    // ---------- Output ----------
    SettingsCard {
        title: "Output"

        Repeater {
            model: ScriptModel {
                values: panel.devices.filter(node => node.isSink)
            }

            AudioDeviceRow {
                required property var modelData
                node: modelData
                selected: modelData === Pipewire.defaultAudioSink
                onActivated: Pipewire.preferredDefaultAudioSink = modelData
            }
        }

        Text {
            visible: !panel.devices.some(node => node.isSink)
            text: "No output devices"
            color: Theme.textMuted
            font.family: Theme.fontMono
            font.pixelSize: Theme.fontSizeNormal
        }
    }

    // ---------- Input ----------
    SettingsCard {
        title: "Input"

        Repeater {
            model: ScriptModel {
                values: panel.devices.filter(node => !node.isSink)
            }

            AudioDeviceRow {
                required property var modelData
                node: modelData
                selected: modelData === Pipewire.defaultAudioSource
                onActivated: Pipewire.preferredDefaultAudioSource = modelData
            }
        }

        Text {
            visible: !panel.devices.some(node => !node.isSink)
            text: "No input devices"
            color: Theme.textMuted
            font.family: Theme.fontMono
            font.pixelSize: Theme.fontSizeNormal
        }
    }
}

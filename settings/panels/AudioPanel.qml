// AudioPanel.qml
// Output and input devices (which one is used, volume and mute) and below them
// the volume of every app that plays sound.

// ---------- Imports ----------
import QtQuick
import Quickshell
import Quickshell.Services.Pipewire
import qs
import qs.settings.controls
import qs.settings.panels
// ---------- Imports ----------

Column {
    // ---------- Properties ----------
    id: panel
    spacing: 24
    // ---------- Properties ----------

    // ---------- Devices ----------
    // Streams are playing or recording apps, not devices.
    readonly property var devices: Pipewire.nodes.values
        .filter(node => node.audio && !node.isStream)
        .sort((a, b) => a.name < b.name ? -1 : 1)
    // ---------- Devices ----------

    // ---------- Apps ----------
    // Only apps that play something, not those that record.
    readonly property var apps: Pipewire.nodes.values
        .filter(node => node.audio && node.isStream && node.isSink)
        .sort((a, b) => a.id - b.id)

    // Volumes are only known for tracked nodes.
    PwObjectTracker {
        objects: [...panel.devices, ...panel.apps]
    }
    // ---------- Apps ----------

    // ---------- Devices ----------
    SettingsSection {
        icon: "\udb83\udfb0"
        title: "Devices"

        // ---------- Output ----------
        SettingsCard {
            icon: "\udb81\udd7e"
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
        // ---------- Output ----------

        // ---------- Input ----------
        SettingsCard {
            icon: "\udb80\udf6c"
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
        // ---------- Input ----------
    }
    // ---------- Devices ----------

    // ---------- Applications ----------
    SettingsSection {
        icon: "\udb80\udc3b"
        title: "Applications"

        SettingsCard {
            icon: "\udb80\udf87"
            title: "Playing sound"

            Repeater {
                model: ScriptModel {
                    values: panel.apps
                }

                AudioAppRow {
                    required property var modelData
                    node: modelData
                }
            }

            Text {
                visible: panel.apps.length === 0
                text: "No app is playing sound"
                color: Theme.textMuted
                font.family: Theme.fontMono
                font.pixelSize: Theme.fontSizeNormal
            }
        }
    }
    // ---------- Applications ----------
}

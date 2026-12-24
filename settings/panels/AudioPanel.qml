// AudioPanel.qml
// Two tabs: output and input devices (which one is used, volume and mute) and
// the volume of every app that plays sound.

import QtQuick
import Quickshell
import Quickshell.Services.Pipewire
import qs
import qs.settings.controls
import qs.settings.panels

Column {
    id: panel
    spacing: 14
    property int tab: 0

    // ---------- Devices ----------
    // Streams are playing or recording apps, not devices.
    readonly property var devices: Pipewire.nodes.values
        .filter(node => node.audio && !node.isStream)
        .sort((a, b) => a.name < b.name ? -1 : 1)

    // ---------- Apps ----------
    // Only apps that play something, not those that record.
    readonly property var apps: Pipewire.nodes.values
        .filter(node => node.audio && node.isStream && node.isSink)
        .sort((a, b) => a.id - b.id)

    // Volumes are only known for tracked nodes.
    PwObjectTracker {
        objects: [...panel.devices, ...panel.apps]
    }

    // ---------- Tabs ----------
    Row {
        spacing: 6

        Repeater {
            model: ["Devices", "Applications"]

            SettingsButton {
                required property string modelData
                required property int index
                text: modelData
                selected: panel.tab === index
                onClicked: panel.tab = index
            }
        }
    }

    // ---------- Devices ----------
    Column {
        visible: panel.tab === 0
        width: parent.width
        spacing: 12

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

    // ---------- Applications ----------
    SettingsCard {
        visible: panel.tab === 1
        title: "Applications"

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

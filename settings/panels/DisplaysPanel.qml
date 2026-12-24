// DisplaysPanel.qml
// Arrangement of the monitors and the settings of the selected one. Nothing
// changes before "Apply", see DisplayStore.qml.

import QtQuick
import qs
import qs.settings.controls
import qs.settings.panels

Column {
    id: panel
    spacing: 12

    // ---------- Selected Monitor ----------
    property string picked
    readonly property var monitor: DisplayStore.monitors.find(entry => entry.name === picked)
        ?? DisplayStore.monitors.find(entry => entry.focused) ?? DisplayStore.monitors[0] ?? null
    readonly property string name: monitor?.name ?? ""
    readonly property var values: DisplayStore.draft[name] ?? null
    readonly property bool active: values !== null && !values.disabled

    Component.onCompleted: DisplayStore.refresh()

    // ---------- Arrangement ----------
    SettingsCard {
        title: "Displays"

        DisplayLayout {
            width: parent.width
            selected: panel.name
            onPicked: name => panel.picked = name
        }

        // Monitors that are off have no place in the picture.
        Row {
            visible: off.count > 0
            spacing: 6

            Repeater {
                id: off
                model: DisplayStore.monitors.filter(entry => DisplayStore.draft[entry.name]?.disabled)
                    .map(entry => entry.name)

                SettingsButton {
                    required property string modelData
                    text: modelData + " (off)"
                    selected: panel.name === modelData
                    onClicked: panel.picked = modelData
                }
            }
        }

        // ---------- Apply ----------
        SettingsRow {
            label: DisplayStore.trying ? "Keep these settings?"
                : DisplayStore.overlapping ? "Displays overlap"
                : DisplayStore.changed ? "Not applied yet" : "Drag a display to move it"
            description: DisplayStore.error !== "" ? DisplayStore.error
                : DisplayStore.trying ? "Going back in " + DisplayStore.secondsLeft + " s. Keep saves them to monitors.lua."
                : DisplayStore.overlapping ? "Move them apart to apply."
                : DisplayStore.changed ? "You can go back after trying it out." : ""

            Row {
                spacing: 6

                SettingsButton {
                    text: DisplayStore.trying ? "Go back" : "Reset"
                    enabled: DisplayStore.trying || DisplayStore.changed
                    onClicked: DisplayStore.trying ? DisplayStore.goBack() : DisplayStore.reset()
                }

                SettingsButton {
                    text: DisplayStore.trying ? "Keep" : "Apply"
                    selected: enabled
                    enabled: DisplayStore.trying
                        || DisplayStore.changed && !DisplayStore.overlapping && !DisplayStore.busy
                    onClicked: DisplayStore.trying ? DisplayStore.keep() : DisplayStore.apply()
                }
            }
        }
    }

    // ---------- Settings ----------
    SettingsCard {
        visible: panel.values !== null
        enabled: !DisplayStore.trying
        opacity: enabled ? 1 : 0.5
        title: [panel.name, panel.monitor?.make, panel.monitor?.model].filter(part => part).join(" · ")

        SettingsRow {
            label: "Enabled"
            description: panel.active && DisplayStore.activeCount < 2 ? "The last display stays on" : ""

            SettingsSwitch {
                checked: panel.active
                enabled: !panel.active || DisplayStore.activeCount > 1
                opacity: enabled ? 1 : 0.4
                onToggled: DisplayStore.change(panel.name, { disabled: panel.active })
            }
        }

        SettingsDropdown {
            visible: panel.active
            label: "Resolution & Refresh Rate"
            value: panel.values?.mode
            options: DisplayStore.modesOf(panel.monitor).map(mode => ({
                label: mode.replace("x", " × ").replace("@", " · ") + " Hz", value: mode }))
            onSelected: mode => DisplayStore.change(panel.name, { mode: mode })
        }

        SettingsRow {
            visible: panel.active
            label: "Orientation"

            SettingsChoice {
                options: [{ label: "Normal", value: 0 }, { label: "90°", value: 1 },
                    { label: "180°", value: 2 }, { label: "270°", value: 3 }]
                value: panel.values?.transform ?? 0
                onSelected: value => DisplayStore.change(panel.name, { transform: value })
            }
        }

        SettingsRow {
            id: scaleRow
            visible: panel.active
            label: "Scale"
            description: "Only sizes that stay sharp"
            readonly property var scales: panel.values ? DisplayStore.scalesOf(panel.values) : [1]

            SettingsStepper {
                value: scaleRow.scales.findIndex(scale => Math.abs(scale - (panel.values?.scale ?? 1)) < 0.001)
                to: scaleRow.scales.length - 1
                text: Math.round((panel.values?.scale ?? 1) * 100) + " %"
                onMoved: index => DisplayStore.change(panel.name, { scale: scaleRow.scales[index] })
            }
        }

        SettingsRow {
            visible: panel.active
            label: "Position X"

            SettingsNumber {
                value: panel.values?.x ?? 0
                onMoved: value => DisplayStore.change(panel.name, { x: value })
            }
        }

        SettingsRow {
            visible: panel.active
            label: "Position Y"

            SettingsNumber {
                value: panel.values?.y ?? 0
                onMoved: value => DisplayStore.change(panel.name, { y: value })
            }
        }
    }
}

// DisplaysPanel.qml
// Arrangement of the monitors, their brightness and the settings of the selected
// one. Brightness and whether the shell is on a monitor change at once, all
// else waits for "Apply", see DisplayStore.qml.

// ---------- Imports ----------
import QtQuick
import Quickshell
import qs.brightness
import qs.config
import qs.settings.controls
import qs.settings.panels
// ---------- Imports ----------

Column {
    // ---------- Properties ----------
    id: panel
    spacing: 12
    // ---------- Properties ----------

    // ---------- Selected Monitor ----------
    property string picked
    readonly property var monitor: DisplayStore.monitors.find(entry => entry.name === picked)
        ?? DisplayStore.monitors.find(entry => entry.focused) ?? DisplayStore.monitors[0] ?? null
    readonly property string name: monitor?.name ?? ""
    readonly property var values: DisplayStore.draft[name] ?? null
    readonly property bool active: values !== null && !values.disabled

    Component.onCompleted: DisplayStore.refresh()
    // ---------- Selected Monitor ----------

    // ---------- Arrangement ----------
    SettingsCard {
        icon: "\udb80\udf79"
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
            icon: "\udb81\udde1"
            label: DisplayStore.trying ? "Keep these settings?"
                : DisplayStore.overlapping ? "Displays overlap"
                : DisplayStore.changed ? "Not applied yet" : "Drag a display to move it"
            description: DisplayStore.error !== "" ? DisplayStore.error
                : DisplayStore.trying ? "Going back in " + DisplayStore.secondsLeft + " s. Keep saves them to the Hyprland config."
                : DisplayStore.overlapping ? "Move them apart to apply."
                : DisplayStore.changed ? "You can go back after trying it out." : ""

            Row {
                spacing: 6

                SettingsButton {
                    icon: "\udb81\udd4c"
                    text: DisplayStore.trying ? "Go back" : "Reset"
                    enabled: DisplayStore.trying || DisplayStore.changed
                    onClicked: DisplayStore.trying ? DisplayStore.goBack() : DisplayStore.reset()
                }

                SettingsButton {
                    icon: "\udb80\udd2c"
                    text: DisplayStore.trying ? "Keep" : "Apply"
                    selected: enabled
                    enabled: DisplayStore.trying
                        || DisplayStore.changed && !DisplayStore.overlapping && !DisplayStore.busy
                    onClicked: DisplayStore.trying ? DisplayStore.keep() : DisplayStore.apply()
                }
            }
        }
        // ---------- Apply ----------
    }
    // ---------- Arrangement ----------

    // ---------- Brightness ----------
    // Hidden if no monitor can be dimmed
    SettingsCard {
        visible: Quickshell.screens.some(screen => BrightnessService.displayFor(screen.name)?.dimmable)
        icon: "\udb80\udcdf"
        title: "Brightness"

        Repeater {
            model: Quickshell.screens

            // Name on the left, slider on the right
            Item {
                id: screenRow
                required property var modelData
                readonly property var display: BrightnessService.displayFor(modelData.name)
                visible: display?.dimmable ?? false
                width: parent ? parent.width : 0
                implicitHeight: slider.height

                // Read again in case it was changed on the monitor itself.
                Component.onCompleted: {
                    if (display)
                        display.refresh();
                }

                SettingsText {
                    id: screenName
                    anchors.verticalCenter: parent.verticalCenter
                    width: Math.min(260, parent.width * 0.4)
                    elide: Text.ElideRight
                    text: [screenRow.modelData.name, screenRow.modelData.model].filter(part => part).join(" · ")
                }

                SettingsSlider {
                    id: slider
                    x: screenName.width + 16
                    width: parent.width - x
                    value: screenRow.display ? screenRow.display.percent : -1
                    onMoved: value => screenRow.display.setPercent(value)

                    BrightnessIcon {
                        anchors.centerIn: parent
                        percent: screenRow.display ? screenRow.display.percent : 0
                    }
                }
            }
        }
    }
    // ---------- Brightness ----------

    // ---------- Settings ----------
    SettingsCard {
        // ---------- Properties ----------
        visible: panel.values !== null
        enabled: !DisplayStore.trying
        opacity: enabled ? 1 : 0.5
        icon: "\udb80\udf79"
        title: [panel.name, panel.monitor?.make, panel.monitor?.model].filter(part => part).join(" · ")
        // ---------- Properties ----------

        // ---------- Settings Row: Enabled ----------
        SettingsRow {
            icon: "\udb81\udc25"
            label: "Enabled"
            description: panel.active && DisplayStore.activeCount < 2 ? "The last display stays on" : ""

            SettingsSwitch {
                checked: panel.active
                enabled: !panel.active || DisplayStore.activeCount > 1
                opacity: enabled ? 1 : 0.4
                onToggled: DisplayStore.change(panel.name, { disabled: panel.active })
            }
        }
        // ---------- Settings Row: Enabled ----------

        // ---------- Shell Row ----------
        // Only for monitors Quickshell sees, so not for those that are off
        SettingsRow {
            id: shellRow
            readonly property bool on: Screens.has(panel.name)
            readonly property bool last: on && Screens.shown.length < 2
            visible: panel.active && Quickshell.screens.some(screen => screen.name === panel.name)
            icon: "\udb80\udf79"
            label: "Quickshell"
            description: last ? "It stays on at least one display"
                : "Bar, menus and popups on this display, the frame stays"

            SettingsSwitch {
                checked: shellRow.on
                enabled: !shellRow.last
                opacity: enabled ? 1 : 0.4
                onToggled: Screens.set(panel.name, !shellRow.on)
            }
        }
        // ---------- Shell Row ----------

        // ---------- Settings Dropdown: Resolution & Refresh Rate ----------
        SettingsDropdown {
            visible: panel.active
            icon: "\udb83\ude51"
            label: "Resolution & Refresh Rate"
            value: panel.values?.mode
            options: DisplayStore.modesOf(panel.monitor).map(mode => ({
                label: mode.replace("x", " × ").replace("@", " · ") + " Hz", value: mode }))
            onSelected: mode => DisplayStore.change(panel.name, { mode: mode })
        }
        // ---------- Settings Dropdown: Resolution & Refresh Rate ----------

        // ---------- Settings Row: Orientation ----------
        SettingsRow {
            visible: panel.active
            icon: "\udb81\udc75"
            label: "Orientation"

            SettingsChoice {
                options: [{ label: "Normal", value: 0 }, { label: "90°", value: 1 },
                    { label: "180°", value: 2 }, { label: "270°", value: 3 }]
                value: panel.values?.transform ?? 0
                onSelected: value => DisplayStore.change(panel.name, { transform: value })
            }
        }
        // ---------- Settings Row: Orientation ----------

        // ---------- Scale Row ----------
        SettingsRow {
            id: scaleRow
            visible: panel.active
            icon: "\udb81\udeed"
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
        // ---------- Scale Row ----------

        // ---------- Settings Row: Position X ----------
        SettingsRow {
            visible: panel.active
            icon: "\udb83\ude73"
            label: "Position X"

            SettingsNumber {
                value: panel.values?.x ?? 0
                onMoved: value => DisplayStore.change(panel.name, { x: value })
            }
        }
        // ---------- Settings Row: Position X ----------

        // ---------- Settings Row: Position Y ----------
        SettingsRow {
            visible: panel.active
            icon: "\udb83\ude79"
            label: "Position Y"

            SettingsNumber {
                value: panel.values?.y ?? 0
                onMoved: value => DisplayStore.change(panel.name, { y: value })
            }
        }
        // ---------- Settings Row: Position Y ----------
    }
    // ---------- Settings ----------
}

// BatteryRules.qml
// The warnings of one battery, folded away at first: for each a percentage and
// what happens then. BatteryGuard.qml carries them out.

// ---------- Imports ----------
import QtQuick
import qs
import qs.bar.popouts
import qs.config
import qs.settings.controls
// ---------- Imports ----------

Column {
    // ---------- Properties ----------
    id: card
    property string device              // "laptop" or the key of a connected one
    property bool open: false

    width: parent ? parent.width : implicitWidth
    spacing: 8

    readonly property var rules: Config.battery.rules.filter(rule => rule.device === device)
    readonly property var active: rules.filter(rule => rule.enabled)
    // ---------- Properties ----------

    // ---------- Change and Add ----------
    // Saved as a whole, so every change writes a new list.
    function change(id, values) {
        Config.battery.rules = Config.battery.rules.map(rule => rule.id === id
            ? Object.assign({}, rule, values) : rule);
    }

    function add() {
        Config.battery.rules = [...Config.battery.rules, { id: Date.now(), enabled: false,
            device: device, below: 20, notify: true, profile: -1, brightness: -1, restore: true }];
    }
    // ---------- Change and Add ----------

    // ---------- Divider ----------
    Rectangle {
        width: parent.width
        height: 1
        color: Theme.surfaceHi
    }
    // ---------- Divider ----------

    // ---------- Open and Close ----------
    SettingsRow {
        icon: "\udb83\ude81"
        label: "Warnings"
        description: card.active.length === 0 ? "Off"
            : "On at " + card.active.map(rule => rule.below + "%").join(" and ")

        SettingsButton {
            text: card.open ? "\uf077" : "\uf078"
            fontFamily: Theme.fontIcon
            onClicked: {
                card.open = !card.open;
                // The first one comes with opening, ready to be switched on.
                if (card.open && card.rules.length === 0)
                    card.add();
            }
        }
    }

    // A number as model, so the rows stay while a value changes.
    Repeater {
        // ---------- Properties ----------
        model: card.open ? card.rules.length : 0
        // ---------- Properties ----------

        // ---------- Entry ----------
        Column {
            // ---------- Properties ----------
            id: entry
            required property int index
            readonly property var rule: card.rules[index] ?? ({})
            width: parent.width
            spacing: 8
            // ---------- Properties ----------

            // ---------- Entry Divider ----------
            Rectangle {
                visible: entry.index > 0
                width: parent.width
                height: 1
                color: Theme.surfaceHi
            }
            // ---------- Entry Divider ----------

            // ---------- Settings Row: Warning ----------
            SettingsRow {
                icon: "\udb80\udc9c"
                label: "Warning"

                Row {
                    spacing: 12

                    SettingsButton {
                        icon: "\udb82\ude7a"
                        text: "Remove"
                        onClicked: Config.battery.rules = Config.battery.rules.filter(rule => rule.id !== entry.rule.id)
                    }

                    SettingsSwitch {
                        anchors.verticalCenter: parent.verticalCenter
                        checked: entry.rule.enabled ?? false
                        onToggled: card.change(entry.rule.id, { enabled: !checked })
                    }
                }
            }
            // ---------- Settings Row: Warning ----------

            // ---------- Settings Row: Warn at ----------
            SettingsRow {
                icon: "\udb80\udc83"
                label: "Warn at"

                SettingsStepper {
                    value: entry.rule.below ?? 20
                    from: 5
                    to: 95
                    step: 5
                    suffix: "%"
                    onMoved: value => card.change(entry.rule.id, { below: value })
                }
            }
            // ---------- Settings Row: Warn at ----------

            // ---------- Settings Row: Notification ----------
            SettingsRow {
                icon: "\udb80\udf65"
                label: "Notification"

                SettingsSwitch {
                    checked: entry.rule.notify ?? false
                    onToggled: card.change(entry.rule.id, { notify: !checked })
                }
            }
            // ---------- Settings Row: Notification ----------

            // ---------- Settings Row: Power profile ----------
            SettingsRow {
                visible: PowerPlans.usable
                icon: "\udb81\udcc5"
                label: "Power profile"

                SettingsChoice {
                    options: [{ label: "Keep", value: -1 },
                        ...PowerPlans.list.map(plan => ({ label: plan.name, value: plan.profile }))]
                    value: entry.rule.profile
                    onSelected: value => card.change(entry.rule.id, { profile: value })
                }
            }
            // ---------- Settings Row: Power profile ----------

            // ---------- Settings Row: Lower brightness ----------
            SettingsRow {
                icon: "\udb80\udcdf"
                label: "Lower brightness"

                Row {
                    spacing: 12

                    SettingsStepper {
                        visible: (entry.rule.brightness ?? -1) >= 0
                        value: entry.rule.brightness ?? 0
                        from: 5
                        to: 95
                        step: 5
                        suffix: "%"
                        onMoved: value => card.change(entry.rule.id, { brightness: value })
                    }

                    SettingsSwitch {
                        anchors.verticalCenter: parent.verticalCenter
                        checked: (entry.rule.brightness ?? -1) >= 0
                        onToggled: card.change(entry.rule.id, { brightness: checked ? -1 : 30 })
                    }
                }
            }
            // ---------- Settings Row: Lower brightness ----------

            // ---------- Settings Row: Undo when charging ----------
            SettingsRow {
                icon: "\udb80\udc84"
                label: "Undo when charging"
                description: "Back to the profile and brightness from before"

                SettingsSwitch {
                    checked: entry.rule.restore ?? false
                    onToggled: card.change(entry.rule.id, { restore: !checked })
                }
            }
            // ---------- Settings Row: Undo when charging ----------
        }
        // ---------- Entry ----------
    }

    SettingsButton {
        visible: card.open
        icon: "\udb81\udc15"
        text: "Add warning"
        onClicked: card.add()
    }
    // ---------- Open and Close ----------
}

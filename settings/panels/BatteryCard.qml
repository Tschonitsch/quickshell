// BatteryCard.qml
// One battery: charge in a ring, what is known about it and its last days.

import QtQuick
import qs
import qs.bar
import qs.settings.controls
import qs.settings.panels

SettingsCard {
    id: card
    required property var device        // UPowerDevice
    property var history: null          // entry of battery-history.py
    property string supplyFolder: "/sys/class/power_supply/"

    readonly property int percent: BatteryInfo.percent(device)
    readonly property bool charging: BatteryInfo.charging(device)
    readonly property bool low: percent <= BatteryInfo.low && !charging
    readonly property color ink: low ? Theme.error : Theme.accent
    readonly property bool laptop: device?.isLaptopBattery ?? false

    title: device?.model || BatteryInfo.kindOf(device).name

    // ---------- Values ----------
    // What a device does not report is left out.
    readonly property var facts: {
        const power = Math.abs(device?.changeRate ?? 0);
        const capacity = device?.energyCapacity ?? 0;
        const empty = device?.timeToEmpty || history?.left || 0;
        const full = device?.timeToFull ?? 0;
        return [
            { label: "Status", value: BatteryInfo.stateName(device) || (low ? "Low" : "In use") },
            { label: "Lasts about", value: !charging && empty > 0 ? BatteryInfo.duration(empty) : "" },
            { label: "Full in", value: charging && full > 0 ? BatteryInfo.duration(full) : "" },
            { label: "Last charged", value: !charging && history?.charged ? new Date(history.charged * 1000)
                .toLocaleDateString(Qt.locale("en_US"), "dddd, d MMM") : "" },
            { label: charging ? "Charge rate" : "Power draw", value: power >= 0.05 ? power.toFixed(1) + " W" : "" },
            { label: "Energy", value: laptop && capacity > 0
                ? (device.energy ?? 0).toFixed(1) + " of " + capacity.toFixed(1) + " Wh" : "" },
            { label: "Health", value: condition.health > 0 ? Math.round(condition.health * 100) + "%" : "" },
            { label: "Charge cycles", value: condition.cycles > 0 ? String(condition.cycles) : "" },
            { label: "Charge limit", value: condition.chargeLimit > 0 && condition.chargeLimit < 100
                ? condition.chargeLimit + "%" : "" }
        ].filter(fact => fact.value !== "");
    }

    BatteryHealth {
        id: condition
        supply: card.laptop ? card.device?.nativePath ?? "" : ""
        folder: card.supplyFolder
    }

    // ---------- Charge ----------
    Row {
        width: parent.width
        spacing: 32

        LoadRing {
            id: ring
            width: 140
            height: 140
            thickness: 12
            icon: BatteryInfo.kindOf(card.device).icon
            iconSize: 22
            iconOffset: -28
            fraction: card.percent / 100
            color: card.ink

            SettingsText {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 12
                text: card.percent
                font.pixelSize: 38
                font.weight: Font.Bold
            }
        }

        // ---------- Facts ----------
        Column {
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width - ring.width - parent.spacing
            spacing: 10

            Repeater {
                model: card.facts

                SettingsInfoRow {
                    required property var modelData
                    label: modelData.label
                    value: modelData.value
                }
            }
        }
    }

    // ---------- Last Days ----------
    Item {
        width: 1
        height: 4
    }

    SettingsText {
        text: graph.visible ? "Last 7 days" : "No history: this device only tells its current charge."
        color: Theme.textMuted
        font.pixelSize: Theme.fontSizeSmall
    }

    BatteryGraph {
        id: graph
        visible: slots.some(value => value !== null)
        width: parent.width
        slots: card.history?.slots ?? []
        color: card.ink
    }

    // ---------- Warnings ----------
    BatteryRules {
        device: card.laptop ? "laptop" : BatteryGuard.keyOf(card.device)
    }
}

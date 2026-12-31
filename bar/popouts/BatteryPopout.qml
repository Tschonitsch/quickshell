// BatteryPopout.qml
// State, charge, power and health of a laptop battery.

// ---------- Imports ----------
import QtQuick
import Quickshell.Services.UPower
import qs
import qs.bar
import qs.bar.popouts
import qs.quick
import qs.settings.controls
import qs.settings.panels
// ---------- Imports ----------

PopoutPage {
    // ---------- Properties ----------
    id: page
    property var battery: null
    readonly property bool draining: PowerPlans.demo || UPower.onBattery
    // ---------- Properties ----------
    // ---------- On Completed ----------
    Component.onCompleted: PowerPlans.refresh()
    // ---------- On Completed ----------

    // ---------- Values from UPower ----------
    readonly property real seconds: page.draining
        ? battery?.timeToEmpty ?? 0 : battery?.timeToFull ?? 0
    readonly property real power: Math.abs(battery?.changeRate ?? 0)
    readonly property real capacity: battery?.energyCapacity ?? 0
    // ---------- Values from UPower ----------

    // ---------- Condition ----------
    // The name differs between laptops (BAT0, BAT1, CMB0 …). The display device
    // has none, so it comes from the battery behind it.
    BatteryHealth {
        id: condition
        supply: UPower.devices.values.find(device => device.isLaptopBattery)?.nativePath ?? ""
    }

    title: PowerPlans.demo ? "Battery (demo)" : "Battery"
    // ---------- Condition ----------

    // ---------- Power Plan ----------
    BarText {
        text: "Power plan"
        color: Theme.textMuted
    }

    Row {
        id: tiles
        visible: PowerPlans.usable
        spacing: 8

        Repeater {
            model: PowerPlans.list

            QuickTile {
                required property var modelData
                width: (page.width - (PowerPlans.list.length - 1) * tiles.spacing) / PowerPlans.list.length
                icon: modelData.icon
                label: modelData.name
                on: PowerPlans.current === modelData.profile
                onClicked: PowerPlans.set(modelData.profile)
            }
        }

        HoverGlide {}
    }

    BarText {
        visible: !PowerPlans.usable
        width: parent.width
        text: "Needs power-profiles-daemon"
        color: Theme.textMuted
    }
    // ---------- Power Plan ----------

    // ---------- Charge ----------
    PopoutRow {
        icon: "\udb80\udefc"
        label: "Status"
        value: BatteryInfo.stateName(page.battery)
    }

    PopoutRow {
        icon: "\udb80\udc79"
        label: "Charge"
        value: BatteryInfo.percent(page.battery) + "%"
    }

    PopoutRow {
        icon: "\udb80\udd50"
        label: page.draining ? "Remaining" : "Full in"
        value: page.seconds > 0 ? BatteryInfo.duration(page.seconds) : ""
    }
    // ---------- Charge ----------

    // ---------- Power ----------
    PopoutRow {
        icon: "\udb80\ude41"
        label: page.draining ? "Power draw" : "Charge rate"
        value: page.power >= 0.05 ? page.power.toFixed(1) + " W" : ""
    }

    PopoutRow {
        icon: "\udb85\udc0b"
        label: "Energy"
        value: page.capacity > 0
            ? (page.battery?.energy ?? 0).toFixed(1) + " / " + page.capacity.toFixed(1) + " Wh" : ""
    }
    // ---------- Power ----------

    // ---------- Condition ----------
    PopoutRow {
        icon: "\udb81\uddf6"
        label: "Health"
        value: condition.health > 0 ? Math.round(condition.health * 100) + "%" : ""
    }

    PopoutRow {
        icon: "\udb80\udc6a"
        label: "Cycles"
        value: condition.cycles > 0 ? condition.cycles : ""
    }

    PopoutRow {
        icon: "\udb80\udf3e"
        label: "Charge limit"
        value: condition.chargeLimit > 0 && condition.chargeLimit < 100 ? condition.chargeLimit + "%" : ""
    }
    // ---------- Condition ----------
}

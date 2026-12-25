// BatteryPopout.qml
// State, charge, power and health of a laptop battery. UPower does not know the
// health, cycles and charge limit of every battery, so they come from sysfs.

import QtQuick
import Quickshell.Io
import Quickshell.Services.UPower
import qs.bar.popouts

PopoutPage {
    id: page
    property var battery: null

    // ---------- Values from UPower ----------
    readonly property real seconds: UPower.onBattery
        ? battery?.timeToEmpty ?? 0 : battery?.timeToFull ?? 0
    readonly property real power: Math.abs(battery?.changeRate ?? 0)
    readonly property real capacity: battery?.energyCapacity ?? 0

    // ---------- Values from sysfs ----------
    // The name differs between laptops (BAT0, BAT1, CMB0 …). The display device
    // has none, so it comes from the battery behind it.
    readonly property string supply:
        UPower.devices.values.find(device => device.isLaptopBattery)?.nativePath ?? ""

    // Some batteries report their charge (µAh) instead of their energy (µWh).
    readonly property real health: ratio(energyFull, energyDesign) || ratio(chargeFull, chargeDesign)
    readonly property int cycles: number(cycleCount)            // 0: not counted
    readonly property int chargeLimit: number(limit)

    // Not every battery has every file, so a missing one is not an error.
    FileView {
        id: energyFull
        path: page.supplyPath("energy_full")
        blockLoading: true
        printErrors: false
    }

    FileView {
        id: energyDesign
        path: page.supplyPath("energy_full_design")
        blockLoading: true
        printErrors: false
    }

    FileView {
        id: chargeFull
        path: page.supplyPath("charge_full")
        blockLoading: true
        printErrors: false
    }

    FileView {
        id: chargeDesign
        path: page.supplyPath("charge_full_design")
        blockLoading: true
        printErrors: false
    }

    FileView {
        id: cycleCount
        path: page.supplyPath("cycle_count")
        blockLoading: true
        printErrors: false
    }

    FileView {
        id: limit
        path: page.supplyPath("charge_control_end_threshold")
        blockLoading: true
        printErrors: false
    }

    // ---------- Helpers ----------
    function supplyPath(name) {
        return supply !== "" ? "/sys/class/power_supply/" + supply + "/" + name : "";
    }

    // 0 if the file is missing or empty
    function number(file) {
        return Number(file.text().trim()) || 0;
    }

    function ratio(full, design) {
        const whole = number(design);
        return whole > 0 ? number(full) / whole : 0;
    }

    function duration(seconds) {
        const minutes = Math.round(seconds / 60);
        return minutes >= 60 ? Math.floor(minutes / 60) + " h " + minutes % 60 + " min" : minutes + " min";
    }

    function stateName(state) {
        switch (state) {
        case UPowerDeviceState.Charging: return "Charging";
        case UPowerDeviceState.Discharging: return "Discharging";
        case UPowerDeviceState.FullyCharged: return "Fully charged";
        case UPowerDeviceState.PendingCharge: return "Plugged in, not charging";
        default: return "";
        }
    }

    title: "Battery"

    // ---------- Charge ----------
    PopoutRow {
        icon: "\udb80\udefc"
        label: "Status"
        value: page.stateName(page.battery?.state)
    }

    PopoutRow {
        icon: "\udb80\udc79"
        label: "Charge"
        value: Math.round((page.battery?.percentage ?? 0) * 100) + "%"
    }

    PopoutRow {
        icon: "\udb80\udd50"
        label: UPower.onBattery ? "Remaining" : "Full in"
        value: page.seconds > 0 ? page.duration(page.seconds) : ""
    }

    // ---------- Power ----------
    PopoutRow {
        icon: "\udb80\ude41"
        label: UPower.onBattery ? "Power draw" : "Charge rate"
        value: page.power >= 0.05 ? page.power.toFixed(1) + " W" : ""
    }

    PopoutRow {
        icon: "\udb85\udc0b"
        label: "Energy"
        value: page.capacity > 0
            ? (page.battery?.energy ?? 0).toFixed(1) + " / " + page.capacity.toFixed(1) + " Wh" : ""
    }

    // ---------- Condition ----------
    PopoutRow {
        icon: "\udb81\uddf6"
        label: "Health"
        value: page.health > 0 ? Math.round(page.health * 100) + "%" : ""
    }

    PopoutRow {
        icon: "\udb80\udc6a"
        label: "Cycles"
        value: page.cycles > 0 ? page.cycles : ""
    }

    PopoutRow {
        icon: "\udb80\udf3e"
        label: "Charge limit"
        value: page.chargeLimit > 0 && page.chargeLimit < 100 ? page.chargeLimit + "%" : ""
    }
}

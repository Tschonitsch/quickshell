// BatteryHealth.qml
// Health, cycles and charge limit of a laptop battery. UPower does not know them
// for every battery, so they come from sysfs. A value of 0 is unknown.

// ---------- Imports ----------
import QtQuick
import Quickshell
import Quickshell.Io
// ---------- Imports ----------

Scope {
    // ---------- Properties ----------
    id: root
    property string supply              // name of the battery, e.g. BAT0
    property string folder: "/sys/class/power_supply/"

    // Some batteries report their charge (µAh) instead of their energy (µWh).
    readonly property real health: ratio(energyFull, energyDesign) || ratio(chargeFull, chargeDesign)
    readonly property int cycles: number(cycleCount)
    readonly property int chargeLimit: number(limit)
    // ---------- Properties ----------

    // ---------- Energy Full ----------
    // Not every battery has every file, so a missing one is not an error.
    FileView {
        id: energyFull
        path: root.supplyPath("energy_full")
        blockLoading: true
        printErrors: false
    }
    // ---------- Energy Full ----------

    // ---------- Energy Design ----------
    FileView {
        id: energyDesign
        path: root.supplyPath("energy_full_design")
        blockLoading: true
        printErrors: false
    }
    // ---------- Energy Design ----------

    // ---------- Charge Full ----------
    FileView {
        id: chargeFull
        path: root.supplyPath("charge_full")
        blockLoading: true
        printErrors: false
    }
    // ---------- Charge Full ----------

    // ---------- Charge Design ----------
    FileView {
        id: chargeDesign
        path: root.supplyPath("charge_full_design")
        blockLoading: true
        printErrors: false
    }
    // ---------- Charge Design ----------

    // ---------- Cycle Count ----------
    FileView {
        id: cycleCount
        path: root.supplyPath("cycle_count")
        blockLoading: true
        printErrors: false
    }
    // ---------- Cycle Count ----------

    // ---------- Limit ----------
    FileView {
        id: limit
        path: root.supplyPath("charge_control_end_threshold")
        blockLoading: true
        printErrors: false
    }
    // ---------- Limit ----------

    // ---------- Helpers ----------
    function supplyPath(name) {
        return supply !== "" ? folder + supply + "/" + name : "";
    }

    // 0 if the file is missing or empty
    function number(file) {
        return Number(file.text().trim()) || 0;
    }

    function ratio(full, design) {
        const whole = number(design);
        return whole > 0 ? number(full) / whole : 0;
    }
    // ---------- Helpers ----------
}

// PowerPlans.qml
// The power plans of power-profiles-daemon, and a pretend battery to look at the
// battery panel on a computer without one. It is gone after a reload.
//
//   qs ipc call battery demo

// ---------- Imports ----------
pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.UPower
// ---------- Imports ----------

Singleton {
    // ---------- Properties ----------
    id: plans
    // ---------- Properties ----------

    // ---------- Demo ----------
    property bool demo: false
    property int demoProfile: PowerProfile.Balanced
    readonly property var demoBattery: ({
        isLaptopBattery: true,
        percentage: 0.68,
        state: UPowerDeviceState.Discharging,
        timeToEmpty: 11520,
        timeToFull: 0,
        changeRate: 12.4,
        energy: 38.1,
        energyCapacity: 56
    })

    IpcHandler {
        target: "battery"

        function demo(): void {
            plans.demo = !plans.demo;
        }
    }
    // ---------- Demo ----------

    // ---------- Plans ----------
    property bool installed: false
    readonly property bool usable: demo || installed
    readonly property int current: demo ? demoProfile : PowerProfiles.profile
    readonly property var list: [
        { profile: PowerProfile.PowerSaver, name: "Power saver", icon: "\uf06c" },
        { profile: PowerProfile.Balanced, name: "Balanced", icon: "\uf24e" },
        { profile: PowerProfile.Performance, name: "Performance", icon: "\uf135" }
    ].filter(plan => plan.profile !== PowerProfile.Performance || demo || PowerProfiles.hasPerformanceProfile)

    function set(profile) {
        if (demo)
            demoProfile = profile;
        else
            PowerProfiles.profile = profile;
    }

    function refresh() {
        check.running = true;
    }

    Process {
        id: check
        running: true
        command: ["sh", "-c", "command -v powerprofilesctl >/dev/null && powerprofilesctl get >/dev/null 2>&1"]
        onExited: code => plans.installed = code === 0
    }
    // ---------- Plans ----------
}

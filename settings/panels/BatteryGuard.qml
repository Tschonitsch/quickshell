// BatteryGuard.qml
// Carries out the battery rules of the settings: when a battery falls to the
// percentage of a rule, it warns, changes the power profile or lowers the
// brightness, and undoes that once the battery is charged again.
//
// A rule has: id, enabled, device, below, notify, profile, brightness, restore
//   device      "laptop" or the key of a connected device
//   profile     PowerProfile, -1 leaves it
//   brightness  percent, -1 leaves it

// ---------- Imports ----------
pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Services.UPower
import qs.bar.popouts
import qs.brightness
import qs.config
import qs.settings.panels
// ---------- Imports ----------

Singleton {
    // ---------- Properties ----------
    id: watch
    // ---------- Properties ----------

    // ---------- Devices ----------
    readonly property var laptop: PowerPlans.demo ? PowerPlans.demoBattery
        : UPower.displayDevice?.isLaptopBattery ? UPower.displayDevice : null
    readonly property var others: UPower.devices.values.filter(device => device.isPresent
        && !device.isLaptopBattery && device.type !== UPowerDeviceType.LinePower)

    // The model stays the same, the path can change after plugging in again.
    function keyOf(device) {
        return device.model || device.nativePath;
    }

    function devicesOf(rule) {
        const mine = laptop ? [{ key: "laptop", name: "Laptop battery", device: laptop }] : [];
        const connected = others.map(device => ({ key: keyOf(device),
            name: device.model || BatteryInfo.kindOf(device).name, device: device }));
        return [...mine, ...connected].filter(entry => rule.device === entry.key);
    }
    // ---------- Devices ----------

    // ---------- State ----------
    // What was done and has not been undone, oldest first. Survives a reload.
    PersistentProperties {
        id: state
        reloadableId: "batteryGuard"
        // A list of { key, rule, profile, profileBefore, dimmed: [{ name, from, to }] }
        // as text, as objects cannot be handed over to the next load.
        property string done: "[]"
    }

    property var prepared: ({})     // keys whose brightness is being read

    function displays() {
        return Quickshell.screens.map(screen => BrightnessService.displayFor(screen.name))
            .filter(display => display?.dimmable);
    }
    // ---------- State ----------

    // ---------- Checking ----------
    function check() {
        const rules = Config.battery.rules.filter(rule => rule.enabled)
            .sort((a, b) => b.below - a.below);     // the lowest has the last word
        let done = JSON.parse(state.done);
        const undo = [];

        // ---------- Over ----------
        done = done.filter(entry => {
            const rule = rules.find(rule => rule.id === entry.rule);
            const found = rule && devicesOf(rule).find(other => rule.id + "/" + other.key === entry.key);
            // A device that is gone for the moment keeps its state.
            const over = !rule || found && (BatteryInfo.charging(found.device)
                || BatteryInfo.percent(found.device) > rule.below + 2);
            if (over && (!rule || rule.restore))
                undo.push(entry);
            return !over;
        });
        restore(undo);
        // ---------- Over ----------

        // ---------- New ----------
        for (const rule of rules) {
            for (const found of devicesOf(rule)) {
                const key = rule.id + "/" + found.key;
                const percent = BatteryInfo.percent(found.device);
                // 0 is what a device reports before it has told anything.
                if (done.some(entry => entry.key === key) || BatteryInfo.charging(found.device)
                        || percent <= 0 || percent > rule.below)
                    continue;
                // The brightness is read first, to know what to go back to.
                if (rule.brightness >= 0 && !prepared[key]) {
                    prepared[key] = true;
                    displays().forEach(display => display.refresh());
                    again.restart();
                    continue;
                }
                delete prepared[key];
                done.push(apply(rule, key, found.name, percent));
            }
        }
        state.done = JSON.stringify(done);
        // ---------- New ----------
    }

    function apply(rule, key, name, percent) {
        const entry = { key: key, rule: rule.id, profile: -1, profileBefore: -1, dimmed: [] };
        if (rule.profile >= 0 && PowerPlans.usable && PowerPlans.current !== rule.profile) {
            entry.profile = rule.profile;
            entry.profileBefore = PowerPlans.current;
            PowerPlans.set(rule.profile);
        }
        if (rule.brightness >= 0) {
            for (const display of displays()) {
                if (display.percent <= rule.brightness)
                    continue;
                entry.dimmed.push({ name: display.name, from: display.percent, to: rule.brightness });
                display.setPercent(rule.brightness);
            }
        }
        if (rule.notify)
            Quickshell.execDetached(["notify-send", "--urgency=critical", "--app-name=Quickshell",
                "--icon=battery-caution", name + " at " + percent + "%", "Time to charge it."]);
        return entry;
    }

    // Back to what was there before the first of these entries, but only what
    // has not been changed by hand since the last one.
    function restore(entries) {
        const plans = entries.filter(entry => entry.profile >= 0);
        if (plans.length > 0 && PowerPlans.current === plans[plans.length - 1].profile)
            PowerPlans.set(plans[0].profileBefore);
        const screens = {};
        for (const entry of entries) {
            for (const dimmed of entry.dimmed)
                screens[dimmed.name] = { from: screens[dimmed.name]?.from ?? dimmed.from, to: dimmed.to };
        }
        for (const [name, dimmed] of Object.entries(screens)) {
            const display = BrightnessService.displayFor(name);
            if (display && display.percent === dimmed.to)
                display.setPercent(dimmed.from);
        }
    }

    Timer {
        interval: 15000
        running: true
        repeat: true
        onTriggered: watch.check()
    }

    // Soon after a change, and for the second step of a rule with brightness.
    Timer {
        id: again
        interval: 3000
        running: true
        onTriggered: watch.check()
    }

    Connections {
        target: Config.battery
        function onRulesChanged() {
            again.restart();
        }
    }

    Connections {
        target: PowerPlans
        function onDemoChanged() {
            again.restart();
        }
    }
    // ---------- Checking ----------
}

// NightLight.qml
// Warmer colors on all screens, by hand or between two times of day.
// hyprsunset does the work and gives the colors back when it ends. Screenshots
// stay as they are.
//
//   qs ipc call nightlight toggle

// ---------- Imports ----------
pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import qs.config
// ---------- Imports ----------

Singleton {
    // ---------- Properties ----------
    id: night
    // ---------- Properties ----------

    // ---------- State ----------
    readonly property var settings: Config.nightLight
    // 0 % is daylight, 100 % is very warm.
    readonly property int temperature: 6500 - settings.strength * 45
    readonly property int minute: clock.hours * 60 + clock.minutes
    // Over midnight if "from" is later than "to"
    readonly property bool inTimes: {
        const from = settings.from, to = settings.to;
        if (!settings.scheduled || from === to)
            return false;
        return from < to ? minute >= from && minute < to : minute >= from || minute < to;
    }
    readonly property bool forced: settings.forced >= 0 && settings.forcedInTimes === inTimes
    readonly property bool active: forced ? settings.forced === 1 : inTimes
    property string error

    function toggle() {
        error = "";
        const next = !active;
        settings.forcedInTimes = inTimes;
        settings.forced = next === inTimes ? -1 : next ? 1 : 0;
    }

    // The times have switched: the choice of the button is over.
    onInTimesChanged: {
        if (settings.forced >= 0 && settings.forcedInTimes !== inTimes)
            settings.forced = -1;
    }

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }
    // ---------- State ----------

    // ---------- Colors ----------
    // A new temperature goes to the running hyprsunset, so nothing flickers.
    onActiveChanged: apply()
    onTemperatureChanged: apply()
    Component.onCompleted: apply()

    function apply() {
        tries = 0;
        update.restart();
    }

    Timer {
        id: update
        interval: 150
        onTriggered: {
            if (!night.active)
                tool.running = false;
            else if (!tool.running)
                night.start();
            else
                Quickshell.execDetached(["hyprctl", "hyprsunset", "temperature", String(night.temperature)]);
        }
    }

    function start() {
        tool.command = ["hyprsunset", "-t", String(temperature)];
        tool.running = true;
    }

    Process {
        id: tool
        stdout: StdioCollector { id: problems }    // it reports its errors there
        onRunningChanged: {
            if (running)
                return;
            if (night.active && !update.running)
                again.restart();
        }
    }

    // Once more if it ends by itself. A hyprsunset that keeps failing is reported.
    property int tries: 0

    Timer {
        id: again
        interval: 300
        onTriggered: {
            if (!night.active || tool.running)
                return;
            if (++night.tries > 5) {
                night.error = problems.text.trim().split("\n").pop() || "hyprsunset does not start";
                return;
            }
            night.start();
        }
    }

    Timer {
        interval: 5000
        running: tool.running
        onTriggered: {
            night.tries = 0;
            night.error = "";
        }
    }

    IpcHandler {
        target: "nightlight"

        function toggle(): void {
            night.toggle();
        }
    }
    // ---------- Colors ----------
}

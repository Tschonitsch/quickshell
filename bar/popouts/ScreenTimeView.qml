// ScreenTimeView.qml
// What the notification center and the settings page of the screen time share: the parts of the day, their colors,
// how times are written and how a window is shown.

// ---------- Imports ----------
import QtQuick
import Quickshell.Wayland
import qs
import qs.bar.popouts
import qs.config
// ---------- Imports ----------

Item {
    // ---------- Properties ----------
    id: page
    signal opened()                     // a window
    signal settingsRequested()
    readonly property int spacing: 12
    // ---------- Properties ----------

    // ---------- On Completed ----------
    Component.onCompleted: ScreenTime.refresh()
    // ---------- On Completed ----------

    // ---------- Refresh Timer ----------
    // Keeps the open page up to date.
    Timer {
        interval: 10000
        running: true
        repeat: true
        onTriggered: ScreenTime.refresh()
    }
    // ---------- Refresh Timer ----------

    // ---------- Parts ----------
    // The four longest, everything else together. Under a minute is left out,
    // unless the day has just begun.
    readonly property var parts: {
        const longer = ScreenTime.programs.filter(entry => entry.seconds >= 60);
        const used = longer.length > 0 ? longer : ScreenTime.programs.filter(entry => entry.seconds >= 1);
        const first = used.slice(0, used.length > 5 ? 4 : 5);
        const rest = used.slice(first.length);
        if (rest.length > 0)
            first.push({ id: "", name: rest.length + " others",
                seconds: rest.reduce((sum, entry) => sum + entry.seconds, 0) });
        return first;
    }
    readonly property real total: parts.reduce((sum, entry) => sum + entry.seconds, 0)
    readonly property real longest: Math.max(1, ...parts.map(entry => entry.seconds))

    // Only colors of the theme: the accent color, then step by step closer to the
    // background. Smaller steps on light themes, so the text stays readable.
    function ink(index) {
        const step = Theme.bg.hslLightness < 0.5 ? 0.12 : 0.09;
        return Qt.tint(Theme.accent, Qt.alpha(Theme.bg, index * step));
    }

    // "2h 04m", at first "42s"
    function duration(seconds) {
        if (seconds > 0 && seconds < 60)
            return Math.floor(seconds) + "s";
        const minutes = Math.floor(seconds / 60);
        return Math.floor(minutes / 60) + "h " + String(minutes % 60).padStart(2, "0") + "m";
    }

    // With days: "3d 04h"
    function longDuration(seconds) {
        const hours = Math.floor(seconds / 3600);
        return hours < 24 ? duration(seconds)
            : Math.floor(hours / 24) + "d " + String(hours % 24).padStart(2, "0") + "h";
    }

    // "14:30", with the day if it was not today
    function moment(time) {
        const date = new Date(time);
        const today = date.toDateString() === new Date().toDateString();
        return (today ? "" : Qt.formatDateTime(date, "d MMM") + ", ") + TimeText.time(date);
    }

    function since(id) {
        const start = ScreenTime.openSince[id];
        return id === "" ? "" : start ? "since " + moment(start) : "closed";
    }

    function show(id) {
        const window = ToplevelManager.toplevels.values.find(entry => entry.appId === id);
        if (!window)
            return;
        window.activate();
        opened();
    }
    // ---------- Parts ----------
}

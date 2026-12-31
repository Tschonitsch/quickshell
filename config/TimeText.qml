// TimeText.qml
// Every time of day the shell shows, in 24 or 12 hours as set under Appearance.
// Typing times, e.g. of an appointment, stays in 24 hours.

// ---------- Imports ----------
pragma Singleton

import QtQuick
import Quickshell
import qs.config
// ---------- Imports ----------

Singleton {
    // ---------- Properties ----------
    readonly property bool half: Config.appearance.hour12
    // ---------- Properties ----------

    // ---------- Functions ----------
    function two(number) {
        return String(number).padStart(2, "0");
    }

    // 14, 5 -> "14:05" or "2:05 PM"
    function of(hours, minutes, seconds) {
        const tail = ":" + two(minutes) + (seconds === undefined ? "" : ":" + two(seconds));
        if (!half)
            return two(hours) + tail;
        return (hours % 12 || 12) + tail + (hours < 12 ? " AM" : " PM");
    }

    function time(date) {
        return of(date.getHours(), date.getMinutes());
    }

    function withSeconds(date) {
        return of(date.getHours(), date.getMinutes(), date.getSeconds());
    }

    // Minutes since midnight
    function fromMinutes(minutes) {
        return of(Math.floor(minutes / 60), minutes % 60);
    }

    // "14:05" from a file or a web service
    function fromText(text) {
        const parts = String(text).split(":");
        return parts.length < 2 ? text : of(Number(parts[0]), Number(parts[1]));
    }

    // A whole hour above a column: "14" or "2pm"
    function hour(value) {
        const hours = Number(value);
        return half ? (hours % 12 || 12) + (hours < 12 ? "am" : "pm") : two(hours);
    }

    // Times inside of a foreign text, like "Dec 24, 10pm"
    function inside(text) {
        return String(text).replace(/\b(\d{1,2})(?::(\d\d))?\s?([ap])m\b/gi, (found, hours, minutes, half_) =>
            of(Number(hours) % 12 + (half_.toLowerCase() === "p" ? 12 : 0), Number(minutes ?? 0)));
    }
    // ---------- Functions ----------
}

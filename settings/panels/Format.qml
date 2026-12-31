// Format.qml
// Shared number formatting for the settings pages.

// ---------- Imports ----------
pragma Singleton

import Quickshell
// ---------- Imports ----------

Singleton {
    // ---------- Bytes ----------
    function bytes(amount) {
        const units = ["B", "KiB", "MiB", "GiB", "TiB", "PiB"];
        let value = amount;
        let unit = 0;
        while (value >= 1024 && unit < units.length - 1) {
            value /= 1024;
            unit++;
        }
        return value.toFixed(unit < 2 ? 0 : 1) + " " + units[unit];
    }
    // ---------- Bytes ----------
}

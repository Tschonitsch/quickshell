// Appearance.qml
// Light or dark mode, color scheme and the Matugen call behind them. Used by the settings page
// and the wallpaper switcher, so both always show the same choice.

// ---------- Imports ----------
pragma Singleton

import QtQuick
import Quickshell
import qs.config
// ---------- Imports ----------

Singleton {
    // ---------- Mode ----------
    // As accepted by "matugen image --mode"
    readonly property var modes: [
        { label: "Dark", value: "dark" },
        { label: "Light", value: "light" }
    ]
    readonly property string mode: Config.wallpaper.mode

    // Saved in config.json. Wallpaper and scheme stay as they are.
    function setMode(value) {
        if (value === mode)
            return;
        Config.wallpaper.mode = value;
        run("");
    }
    // ---------- Mode ----------

    // ---------- Scheme ----------
    // As accepted by "matugen image --type"
    readonly property var schemes: [
        "scheme-content", "scheme-expressive", "scheme-fidelity",
        "scheme-fruit-salad", "scheme-monochrome", "scheme-neutral",
        "scheme-rainbow", "scheme-tonal-spot", "scheme-vibrant", "scheme-smart"
    ]
    readonly property string scheme: Config.wallpaper.scheme

    // Saved in config.json. Wallpaper and mode stay as they are.
    function setScheme(value) {
        if (value === scheme)
            return;
        Config.wallpaper.scheme = value;
        run("");
    }
    // ---------- Scheme ----------

    // ---------- Matugen ----------
    // Uses the saved scheme and mode. Without a path, only the colors of the
    // wallpaper on screen are generated again.
    function run(path) {
        // Detached: continues even if the window is closed right away.
        Quickshell.execDetached(["bash", Quickshell.shellPath("wallpaper/apply.sh"),
            path, Config.wallpaper.scheme, Config.wallpaper.mode]);
    }
    // ---------- Matugen ----------
}

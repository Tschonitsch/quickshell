// Screens.qml
// The monitors the shell is shown on, chosen on the settings page "Displays".
// Bar, menus and popups only use these. The frame and the lock screen cover
// every monitor in any case.

// ---------- Imports ----------
pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Hyprland
import qs.config
// ---------- Imports ----------

Singleton {
    // ---------- Properties ----------
    id: root

    // If none of the chosen ones is connected, all of them: without the bar and
    // the menus there is no way back to the setting.
    readonly property var shown: {
        const chosen = Quickshell.screens.filter(screen => !Config.displays.off.includes(screen.name));
        return chosen.length > 0 ? chosen : Quickshell.screens;
    }
    // ---------- Properties ----------

    // ---------- Functions ----------
    function has(name) {
        return shown.some(screen => screen.name === name);
    }

    // The screen of that name, else the focused one, else the first
    function pick(name = "") {
        return shown.find(screen => screen.name === name)
            ?? shown.find(screen => screen.name === Hyprland.focusedMonitor?.name)
            ?? shown[0];
    }

    function set(name, on) {
        const off = Config.displays.off.filter(other => other !== name);
        Config.displays.off = on ? off : off.concat(name);
    }
    // ---------- Functions ----------
}

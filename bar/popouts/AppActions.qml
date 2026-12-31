// AppActions.qml
// What can be done with an open window: what the app itself offers in its
// desktop entry (e.g. "New Window"), then ways to close it.

// ---------- Imports ----------
import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import qs.bar
// ---------- Imports ----------

Column {
    // ---------- Properties ----------
    id: menu
    required property var window        // Toplevel
    property bool asking: false         // really force it?
    readonly property var entry: DesktopEntries.heuristicLookup(window.appId)
    readonly property var actions: entry ? [...entry.actions] : []
    readonly property var windows: ToplevelManager.toplevels.values
        .filter(other => other.appId === menu.window.appId)
    signal done()       // something was started
    // ---------- Properties ----------

    // ---------- Force Quit ----------
    // Ends the process at once. Apps with one process for all windows lose all.
    function forceQuit() {
        const address = Hyprland.toplevels.values.find(other => other.wayland === window)?.address;
        if (address)
            Hyprland.dispatch("hl.dsp.window.kill({ window = 'address:0x" + address.replace(/^0x/, "") + "' })");
    }
    // ---------- Force Quit ----------

    // ---------- App ----------
    Repeater {
        model: menu.actions

        MenuEntry {
            required property var modelData
            label: modelData.name
            onClicked: {
                modelData.execute();
                menu.done();
            }
        }
    }

    MenuLine {
        visible: menu.actions.length > 0
    }
    // ---------- App ----------

    // ---------- Closing ----------
    MenuEntry {
        label: "Close window"
        onClicked: menu.window.close()
    }

    MenuEntry {
        visible: menu.windows.length > 1
        label: "Close all " + menu.windows.length + " windows"
        onClicked: {
            for (const other of [...menu.windows])
                other.close();
        }
    }

    MenuEntry {
        label: menu.asking ? "Really force quit?" : "Force quit"
        danger: true
        onClicked: {
            if (menu.asking)
                menu.forceQuit();
            else
                menu.asking = true;
        }
    }
    // ---------- Closing ----------
}

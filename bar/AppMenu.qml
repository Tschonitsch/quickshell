// AppMenu.qml
// Menu of an open window: what the app itself offers in its desktop entry (e.g.
// "New Window"), then ways to close it.

import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland

BarMenu {
    id: popup
    property var window: null           // Toplevel
    property bool asking: false         // really force it?
    readonly property var entry: window ? DesktopEntries.heuristicLookup(window.appId) : null
    readonly property var actions: entry ? [...entry.actions] : []
    readonly property var windows: window
        ? ToplevelManager.toplevels.values.filter(other => other.appId === window.appId) : []

    function openFor(item, target) {
        window = target;
        asking = false;
        openAt(item);
    }

    // Ends the process at once. Apps with one process for all windows lose all.
    function forceQuit() {
        const address = Hyprland.toplevels.values.find(other => other.wayland === window)?.address;
        if (address)
            Hyprland.dispatch("hl.dsp.window.kill({ window = 'address:0x" + address.replace(/^0x/, "") + "' })");
    }

    // The window can also close by itself.
    Connections {
        target: popup.window
        function onClosed() {
            popup.close();
            popup.window = null;
        }
    }

    // ---------- App ----------
    Repeater {
        model: popup.actions

        MenuEntry {
            required property var modelData
            label: modelData.name
            onClicked: {
                modelData.execute();
                popup.close();
            }
        }
    }

    MenuLine {
        visible: popup.actions.length > 0
    }

    // ---------- Closing ----------
    MenuEntry {
        label: "Close window"
        onClicked: {
            popup.window.close();
            popup.close();
        }
    }

    MenuEntry {
        visible: popup.windows.length > 1
        label: "Close all " + popup.windows.length + " windows"
        onClicked: {
            for (const other of [...popup.windows])
                other.close();
            popup.close();
        }
    }

    MenuEntry {
        label: popup.asking ? "Really force quit?" : "Force quit"
        danger: true
        onClicked: {
            if (!popup.asking) {
                popup.asking = true;
                return;
            }
            popup.forceQuit();
            popup.close();
        }
    }
}

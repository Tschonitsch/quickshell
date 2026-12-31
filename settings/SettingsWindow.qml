// SettingsWindow.qml
// Standalone settings window. Every open creates a fresh window, because one
// that was closed from outside (e.g. Mod+C in Hyprland) cannot be shown again
// reliably.
//
//   qs ipc call settings toggle | open | close | page <title>

// ---------- Imports ----------
import QtQuick
import Quickshell
import Quickshell.Io
import qs
import qs.settings
// ---------- Imports ----------

Scope {
    // ---------- Properties ----------
    id: root
    // ---------- Properties ----------

    // ---------- Options ----------
    // Initial size; the window can be resized freely above the minimum.
    // Tall enough for the whole dashboard, but never taller than a screen.
    readonly property size initialSize: Qt.size(1330,
        Math.min(1120, Math.min(...Quickshell.screens.map(screen => screen.height)) - 80))
    readonly property size smallestSize: Qt.size(860, 480)
    // ---------- Options ----------

    // ---------- Open and Close ----------
    property string startPage: ""       // title of a page or section, empty for the first page

    function open(page = "") {
        startPage = page;
        // Already open, maybe on another workspace: reopen it here.
        loader.active = false;
        loader.active = true;
    }

    function close() {
        loader.active = false;
    }
    // ---------- Open and Close ----------

    // ---------- Window ----------
    LazyLoader {
        id: loader

        FloatingWindow {
            id: window
            title: "Settings"
            color: Theme.bg
            implicitWidth: root.initialSize.width
            implicitHeight: root.initialSize.height
            // Floating is set in ~/.config/hypr/rules/apps.lua,
            // matched by the title above.
            minimumSize: root.smallestSize

            // Closed from outside: discard the window as well. Deferred so it is
            // not destroyed inside its own signal.
            onClosed: Qt.callLater(root.dropWindow, window)

            SettingsView {
                anchors.fill: parent
                Component.onCompleted: open(root.startPage)
            }

            Shortcut {
                sequence: "Escape"
                onActivated: Qt.callLater(root.dropWindow, window)
            }
        }
    }

    // Discard only the given window, not one that was opened in the meantime.
    function dropWindow(target) {
        if (loader.item === target)
            loader.active = false;
    }
    // ---------- Window ----------

    // ---------- IPC ----------
    IpcHandler {
        target: "settings"

        function toggle(): void {
            if (loader.active)
                root.close();
            else
                root.open();
        }

        function open(): void {
            root.open();
        }

        function close(): void {
            root.close();
        }

        function page(title: string): void {
            root.open(title);
        }
    }
    // ---------- IPC ----------
}

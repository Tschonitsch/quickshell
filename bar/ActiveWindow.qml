// ActiveWindow.qml
// Icon and name of the program that was used last on the visible workspace of a
// monitor. While the mouse is over it, the panel below lists all windows and
// the tray.

// ---------- Imports ----------
import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import qs
import qs.bar.popouts
import qs.launcher
// ---------- Imports ----------

Item {
    // ---------- Properties ----------
    id: label
    required property ShellScreen screen
    property var popouts: null          // BarPopout that shows the list
    readonly property Component details: panel
    readonly property var windows: (Hyprland.monitorFor(screen)?.activeWorkspace?.toplevels.values ?? [])
        .map(window => window.wayland).filter(window => window)
    // The other monitor keeps its title while this one is used.
    property var lastWindow: null
    readonly property var active: ToplevelManager.activeToplevel
    readonly property var window: windows.find(entry => entry === active)
        ?? windows.find(entry => entry === lastWindow) ?? windows[0] ?? null
    // ---------- Properties ----------

    // ---------- Remember ----------
    function remember() {
        if (windows.includes(active))
            lastWindow = active;
    }
    // ---------- Remember ----------

    // ---------- Handlers ----------
    // Later, because "window" itself depends on the remembered one.
    onActiveChanged: Qt.callLater(remember)
    onWindowsChanged: Qt.callLater(remember)
    // ---------- Handlers ----------

    // ---------- Name ----------
    // An empty workspace has no id, and looking that up finds some random program.
    // Without a desktop entry "org.example.app" becomes "App". The list is
    // mentioned, so the name is looked up again once it is loaded.
    readonly property string appId: window?.appId ?? ""
    readonly property string shortId: appId.split(".").pop()
    readonly property string programName: appId !== "" && DesktopEntries.applications.values.length > 0
        && DesktopEntries.heuristicLookup(appId)?.name || shortId.charAt(0).toUpperCase() + shortId.slice(1)

    readonly property string icon: appId !== "" && DesktopEntries.applications.values.length > 0
        && DesktopEntries.heuristicLookup(appId)?.icon || appId

    width: row.width + 28

    HoverHandler {
        cursorShape: Qt.PointingHandCursor
        onHoveredChanged: {
            if (hovered)
                label.popouts?.enter(label, panel);
            else
                label.popouts?.leave(label);
        }
    }

    Component {
        id: panel

        WindowsPopout {
            screen: label.screen
            current: label.window
            onDone: label.popouts.close()
        }
    }

    BarPill {
        anchors.verticalCenter: parent.verticalCenter
        width: parent.width
    }

    Row {
        id: row
        x: 14
        height: parent.height
        spacing: 10

        TintedIcon {
            visible: label.window !== null
            anchors.verticalCenter: parent.verticalCenter
            source: label.window === null ? "" : IconIndex.source(label.icon)
                || Quickshell.iconPath("application-x-executable", true)
        }

        BarText {
            height: parent.height
            width: Math.min(implicitWidth, 160)
            elide: Text.ElideRight
            text: label.programName || "Desktop"
            color: Theme.text
            // Even strokes; the curve rendering of the icons looks jagged on small text.
            renderType: Text.NativeRendering
            font.pixelSize: Theme.fontSizeNormal
        }
    }
    // ---------- Name ----------
}

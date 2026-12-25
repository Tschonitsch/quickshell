// ActiveWindow.qml
// Name of the program that was used last on the visible workspace of a monitor.

import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import qs

BarText {
    id: label
    required property ShellScreen screen
    property int maximumWidth: 280
    readonly property var windows: (Hyprland.monitorFor(screen)?.activeWorkspace?.toplevels.values ?? [])
        .map(window => window.wayland).filter(window => window)
    // The other monitor keeps its title while this one is used.
    property var lastWindow: null
    readonly property var active: ToplevelManager.activeToplevel
    readonly property var window: windows.find(entry => entry === active)
        ?? windows.find(entry => entry === lastWindow) ?? windows[0] ?? null

    function remember() {
        if (windows.includes(active))
            lastWindow = active;
    }

    // Later, because "window" itself depends on the remembered one.
    onActiveChanged: Qt.callLater(remember)
    onWindowsChanged: Qt.callLater(remember)

    // ---------- Name ----------
    // An empty workspace has no id, and looking that up finds some random program.
    // Without a desktop entry "org.example.app" becomes "App". The list is
    // mentioned, so the name is looked up again once it is loaded.
    readonly property string appId: window?.appId ?? ""
    readonly property string shortId: appId.split(".").pop()
    readonly property string programName: appId !== "" && DesktopEntries.applications.values.length > 0
        && DesktopEntries.heuristicLookup(appId)?.name || shortId.charAt(0).toUpperCase() + shortId.slice(1)

    text: programName || "Desktop"
    width: Math.min(implicitWidth, maximumWidth)
    elide: Text.ElideRight
    color: Theme.textDim
    // Even strokes; the curve rendering of the icons looks jagged on small text.
    renderType: Text.NativeRendering
    font.pixelSize: Theme.fontSizeNormal + 1
    font.weight: Font.Medium
}

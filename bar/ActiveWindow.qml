// ActiveWindow.qml
// Title of the window that was used last on the visible workspace of a monitor.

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

    text: window?.title || "Desktop"
    width: Math.min(implicitWidth, maximumWidth)
    elide: Text.ElideRight
    color: Theme.text
    // Even strokes; the curve rendering of the icons looks jagged on small text.
    renderType: Text.NativeRendering
    font.pixelSize: Theme.fontSizeNormal + 1
    font.weight: Font.Medium
}

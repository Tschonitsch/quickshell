// NotificationCenterPopup.qml
// Window of the notification center in the top right corner. Closes with Esc
// or an outside click and slides out to the right. Also opens when the mouse
// rests at the right edge below the bar, and then closes when the mouse leaves.

import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import qs
import qs.config
import qs.frame
import qs.notifications

EdgeMenu {
    id: root
    name: "notification-center"
    // Below the bar. Its own curve is part of the window, so the visible gap is
    // always the same.
    topMargin: 82 - Theme.frameRadius
    // Opened by hover it must not take the keyboard away from other windows.
    keyboard: !openedByHover
    closeOnLeave: openedByHover
    onActiveChanged: {
        if (active)
            NotificationService.hideAllPopups();
    }

    content: Component {
        NotificationCenterView {
            color: "transparent"        // drawn by the frame panel
            notifs: [...NotificationService.notifications].reverse()
            dnd: Config.notifications.doNotDisturb
            timeTextFor: id => NotificationService.relativeTime(id)
            onDndToggled: NotificationService.toggleDnd()
            onClearRequested: NotificationService.clearAll()
        }
    }

    // ---------- Opening by Hover ----------
    // hasFullscreen is also true for maximized windows, so additionally check
    // that a window on this screen is really fullscreen.
    function fullscreenOn(screen) {
        const monitor = Hyprland.monitorFor(screen);
        return !!monitor?.activeWorkspace?.hasFullscreen
            && ToplevelManager.toplevels.values.some(toplevel =>
                toplevel.fullscreen && toplevel.screens.includes(screen));
    }

    function hoverOpen(screen) {
        if (!fullscreenOn(screen))
            open(screen.name, true);
    }

    // ---------- Requests from Other Components ----------
    Connections {
        target: NotificationService
        function onCenterRequested() {
            root.open();
        }
    }
}

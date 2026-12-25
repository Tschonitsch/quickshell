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
    signal settingsRequested()
    name: "notification-center"
    // From below the bar to the frame at the bottom, like the quick menu
    readonly property int gap: 40
    readonly property int upper: (Config.bar.enabled ? 42 : Theme.frameWidth) + gap
    readonly property int panelHeight:
        (targetScreen?.height ?? 1080) - upper - gap - Theme.frameWidth
    property bool typing: false             // a reply

    topMargin: upper - Theme.frameRadius    // its own curve is part of the window
    // Opened by hover it must not take the keyboard away from other windows.
    keyboard: !openedByHover || typing
    closeOnLeave: openedByHover && !typing
    // After leaving, the mouse is no longer at the edge and may come right back.
    reopenPause: openedByHover ? 0 : 400
    onActiveChanged: {
        NotificationService.centerOpen = active;
        if (active)
            NotificationService.hideAllPopups();
        else
            typing = false;
    }

    content: Component {
        NotificationCenterView {
            implicitHeight: root.panelHeight
            notifs: [...NotificationService.notifications].reverse()
            timeTextFor: id => NotificationService.relativeTime(id)
            isEarlier: id => NotificationService.isEarlier(id)
            onTypingStarted: root.typing = true
            onSettingsRequested: {
                root.close();
                root.settingsRequested();
            }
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

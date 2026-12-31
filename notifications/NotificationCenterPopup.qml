// NotificationCenterPopup.qml
// Window of the notification center in the top right corner. Closes with Esc
// or an outside click and slides out to the right. Also opens when the mouse
// rests at the right edge below the bar, and then closes when the mouse leaves.

// ---------- Imports ----------
import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import qs.frame
import qs.notifications
// ---------- Imports ----------

EdgeMenu {
    // ---------- Properties ----------
    id: root
    signal settingsRequested()
    signal statsRequested()
    signal screenTimeRequested()
    name: "notification-center"
    belowBar: true                        // like the quick menu
    property bool typing: false             // a reply

    // Opened by hover it must not take the keyboard away from other windows.
    keyboard: !openedByHover || typing
    closeOnLeave: openedByHover && !typing
    keysOnHover: true                     // for Tab between the tabs
    // After leaving, the mouse is no longer at the edge and may come right back.
    reopenPause: openedByHover ? 0 : 400
    // ---------- Properties ----------
    // ---------- On Active Changed ----------
    onActiveChanged: {
        NotificationService.centerOpen = active;
        if (active)
            NotificationService.hideAllPopups();
        else
            typing = false;
    }
    // ---------- On Active Changed ----------

    // ---------- Content ----------
    content: Component {
        NotificationCenterView {
            implicitHeight: root.panelHeight
            notifs: [...NotificationService.notifications].reverse()
            timeTextFor: id => NotificationService.relativeTime(id)
            onTypingStarted: root.typing = true
            onSettingsRequested: {
                root.close();
                root.settingsRequested();
            }
            onStatsRequested: {
                root.close();
                root.statsRequested();
            }
            onScreenTimeRequested: {
                root.close();
                root.screenTimeRequested();
            }
            onWindowShown: root.close()
        }
    }
    // ---------- Content ----------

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
    // ---------- Opening by Hover ----------

    // ---------- Requests from Other Components ----------
    Connections {
        target: NotificationService
        function onCenterRequested() {
            root.open();
        }
    }
    // ---------- Requests from Other Components ----------
}

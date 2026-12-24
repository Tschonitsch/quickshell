// Notifications.qml
// Assembles the notification system: popups per monitor, center, IPC.
//
//   NotificationService      receives and stores notifications
//   NotificationToasts       popups in the top right corner
//   NotificationCenterPopup  window with all notifications
//   NotificationCenterView   content of that window
//   NotificationCard         look of a single notification
//
//   qs ipc call notifications toggleCenter | closeCenter | dnd | status
//   qs ipc call notifications toggleCenterOn <monitor>

import QtQuick
import Quickshell
import Quickshell.Io
import qs.config
import qs.notifications

Scope {
    // ---------- Popups ----------
    Variants {
        model: Quickshell.screens
        NotificationToasts {}
    }

    // ---------- Center ----------
    NotificationCenterPopup {
        id: center
    }

    // ---------- IPC ----------
    IpcHandler {
        target: "notifications"

        function toggleCenter(): void {
            center.toggle("");
        }

        function toggleCenterOn(screenName: string): void {
            center.toggle(screenName);
        }

        function closeCenter(): void {
            center.close();
        }

        function dnd(): void {
            NotificationService.toggleDnd();
        }

        // ~/.config/hypr/scripts/dnd.sh looks for "dnd on" in this text.
        function status(): string {
            return NotificationService.notifications.length + " tracked, "
                + NotificationService.popupIds.length + " popups, dnd "
                + (Config.notifications.doNotDisturb ? "on" : "off")
                + ", center " + (center.active ? "open on " + center.screenName : "closed");
        }
    }
}

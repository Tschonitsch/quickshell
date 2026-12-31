// Notifications.qml
// Assembles the notification system: popups per monitor, center, IPC.
//
//   NotificationService      receives and stores notifications
//   NotificationToasts       popups in the top right corner
//   NotificationCenterPopup  window with all notifications
//   NotificationCenterView   content of that window
//   NotificationGroup        all notifications of one app
//   NotificationCard         look of a single notification
//   NotificationButton       button on it
//   KeptNotification         copy of a notification whose popup was clicked
//   NotificationInfo         icon, app and file of a notification
//   DndCard                  Do Not Disturb and when it ends
//
//   qs ipc call notifications toggleCenter | closeCenter | dnd | status
//   qs ipc call notifications toggleCenterOn <monitor>
//   qs ipc call notifications apps

// ---------- Imports ----------
import QtQuick
import Quickshell
import Quickshell.Io
import qs.config
import qs.notifications
// ---------- Imports ----------

Scope {
    // ---------- Properties ----------
    id: root
    signal pageRequested(string page)     // title of a settings page
    // ---------- Properties ----------

    // ---------- Hover Open ----------
    // The mouse rests at the right edge of this screen.
    function hoverOpen(screen) {
        center.hoverOpen(screen);
    }
    // ---------- Hover Open ----------

    // ---------- Popups ----------
    Variants {
        model: Screens.shown

        // The window only exists while there are popups on this monitor.
        LazyLoader {
            id: popups
            required property var modelData
            readonly property bool wanted: NotificationService.popupsOn(modelData.name).length > 0
            onWantedChanged: update()
            Component.onCompleted: update()

            // Stays until the last card has slid out.
            function update() {
                if (wanted)
                    active = true;
                else if (item?.empty)
                    Qt.callLater(() => active = wanted);
            }

            NotificationToasts {
                modelData: popups.modelData
                onEmptyChanged: popups.update()
            }
        }
    }
    // ---------- Popups ----------

    // ---------- Center ----------
    NotificationCenterPopup {
        id: center
        onSettingsRequested: root.pageRequested("Notifications")
        onStatsRequested: root.pageRequested("Notification Stats")
        onScreenTimeRequested: root.pageRequested("Screen Time")
    }
    // ---------- Center ----------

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

        // For the lock screen: [{ name, count }], newest first. Without the
        // content, everyone can see that screen.
        function apps(): string {
            const counts = new Map();
            for (const notif of [...NotificationService.notifications].reverse()) {
                const name = notif.appName || "Unknown";
                counts.set(name, (counts.get(name) ?? 0) + 1);
            }
            return JSON.stringify([...counts].map(([name, count]) => ({ name: name, count: count })));
        }

        // ~/.config/hypr/scripts/dnd.sh looks for "dnd on" in this text.
        function status(): string {
            return NotificationService.notifications.length + " tracked, "
                + NotificationService.popupIds.length + " popups, dnd "
                + (Config.notifications.doNotDisturb ? "on" : "off")
                + ", center " + (center.active ? "open on " + center.screenName : "closed");
        }
    }
    // ---------- IPC ----------
}

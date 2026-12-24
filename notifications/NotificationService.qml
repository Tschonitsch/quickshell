// NotificationService.qml
// Receives all desktop notifications (org.freedesktop.Notifications) and
// keeps their state. Nothing is drawn here.
//
//   notifications -> everything not dismissed yet (for the center)
//   popupIds      -> those of them that are currently shown as popups
//
// When a popup expires, only its id leaves popupIds. The notification itself
// stays in the center until it is dismissed.

pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Services.Notifications
import qs.config

Singleton {
    id: root

    // Asks the notification center window to open.
    signal centerRequested()

    // ---------- State ----------
    readonly property var notifications: server.trackedNotifications.values
    readonly property var popupIds: JSON.parse(saved.popupIdsJson)
    // Id -> { time: arrival in ms, screen: monitor name }
    readonly property var info: JSON.parse(saved.infoJson)

    // Survives config reloads, e.g. when Matugen changes the colors. Lists and
    // objects would get lost on the way, so they are stored as JSON.
    PersistentProperties {
        id: saved
        reloadableId: "notificationState"
        property string popupIdsJson: "[]"
        property string infoJson: "{}"
    }

    // ---------- Actions ----------
    function setPopupIds(ids) {
        saved.popupIdsJson = JSON.stringify(ids);
    }

    function hidePopup(id) {
        root.setPopupIds(root.popupIds.filter(other => other !== id));
    }

    // Transient notifications are gone after their popup, others stay in the center.
    function expirePopup(notif) {
        root.hidePopup(notif.id);
        if (notif.transient)
            notif.expire();
    }

    // Removes the oldest popups beyond the limit for good. They do not come back
    // when there is room again, but stay in the center.
    function trimPopups() {
        for (const screen of Quickshell.screens) {
            const surplus = root.popupsOn(screen.name).slice(Config.notifications.maxPopups);
            for (const notif of surplus)
                root.expirePopup(notif);
        }
    }

    Connections {
        target: Config.notifications
        function onMaxPopupsChanged() {
            root.trimPopups();
        }
    }

    function hideAllPopups() {
        root.setPopupIds([]);
    }

    function toggleDnd() {
        Config.notifications.doNotDisturb = !Config.notifications.doNotDisturb;
    }

    function clearAll() {
        root.hideAllPopups();
        for (const notif of [...root.notifications])
            notif.dismiss();
    }

    // ---------- Queries ----------
    // Popups of one monitor, newest first.
    function popupsOn(screenName) {
        return root.notifications
            .filter(notif => root.popupIds.includes(notif.id)
                && root.info[notif.id]?.screen === screenName)
            .reverse();
    }

    // "just now", "5 min ago" and so on; the clock keeps the text up to date.
    function relativeTime(id) {
        const arrived = root.info[id]?.time;
        if (!arrived)
            return "";
        const minutes = Math.floor((clock.date.getTime() - arrived) / 60000);
        if (minutes < 1)
            return "just now";
        if (minutes < 60)
            return minutes + " min ago";
        if (minutes < 1440)
            return Math.floor(minutes / 60) + " h ago";
        return Qt.formatDate(new Date(arrived), "yyyy-MM-dd");
    }

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    // The configured monitor if it is connected, otherwise the focused one.
    function targetScreen() {
        const names = Quickshell.screens.map(screen => screen.name);
        const wanted = Config.notifications.monitor;
        if (names.includes(wanted))
            return wanted;
        return Hyprland.focusedMonitor?.name ?? names[0] ?? "";
    }

    // ---------- Receiving ----------
    NotificationServer {
        id: server
        keepOnReload: true
        persistenceSupported: true
        bodySupported: true
        bodyMarkupSupported: true
        bodyHyperlinksSupported: true
        imageSupported: true
        actionsSupported: true

        onNotification: notif => {
            notif.tracked = true;

            // Carried over from before a reload: already known, do not pop up again.
            if (notif.lastGeneration)
                return;

            // Store arrival data and drop entries of dismissed notifications.
            const info = {};
            for (const known of root.notifications) {
                if (root.info[known.id])
                    info[known.id] = root.info[known.id];
            }
            info[notif.id] = { time: Date.now(), screen: root.targetScreen() };
            saved.infoJson = JSON.stringify(info);

            // Critical notifications ignore Do Not Disturb.
            if (!Config.notifications.doNotDisturb
                    || notif.urgency === NotificationUrgency.Critical)
                root.setPopupIds([...root.popupIds.filter(id => id !== notif.id), notif.id]);
            // Deferred: the new notification joins the list after this handler.
            Qt.callLater(root.trimPopups);
        }
    }

    // ---------- Cleanup ----------
    Connections {
        target: server.trackedNotifications
        function onObjectRemovedPost(notif) {
            if (notif)
                root.hidePopup(notif.id);
        }
    }
}

// NotificationService.qml
// Receives all desktop notifications (org.freedesktop.Notifications) and
// keeps their state. Nothing is drawn here.
//
//   notifications -> everything not dismissed yet (for the center)
//   popupIds      -> those of them that are currently shown as popups
//
// When a popup expires, only its id leaves popupIds. The notification itself
// stays in the center until it is dismissed. A click on a popup leaves a copy
// there, because the original is gone after its action.

// ---------- Imports ----------
pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Services.Notifications
import qs.config
import qs.notifications
// ---------- Imports ----------

Singleton {
    // ---------- Properties ----------
    id: root

    // Asks the notification center window to open.
    signal centerRequested()
    // ---------- Properties ----------

    // ---------- State ----------
    readonly property var notifications: [...server.trackedNotifications.values, ...kept]
        .sort((a, b) => (info[a.id]?.time ?? 0) - (info[b.id]?.time ?? 0))
    property var kept: []           // KeptNotification objects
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
        property string keptJson: "[]"
        onLoaded: root.kept = JSON.parse(keptJson).map(record => root.createKept(record))
    }
    // ---------- State ----------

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
    // ---------- Actions ----------

    // ---------- Clicked Popups ----------
    Component {
        id: keptNotification

        KeptNotification {
            id: entry
            onDismissed: root.forget(entry)
        }
    }

    function createKept(record) {
        return keptNotification.createObject(root, { record: record });
    }

    function setKept(list) {
        root.kept = list;
        saved.keptJson = JSON.stringify(list.map(entry => entry.record));
    }

    function forget(entry) {
        root.setKept(root.kept.filter(other => other !== entry));
        if (entry.image.startsWith("file://" + root.pictureFolder))
            Quickshell.execDetached(["rm", "-f", entry.image.slice(7)]);
        entry.destroy();
    }

    // Pictures sent as data are gone with the original, so they are saved here.
    readonly property string pictureFolder: Quickshell.env("XDG_RUNTIME_DIR") + "/quickshell-notification-"

    function picturePath(notif) {
        return root.pictureFolder + notif.id + ".png";
    }

    // Runs the default action of a clicked popup. "picture" is the saved file, if any.
    function openPopup(notif, picture) {
        const action = [...notif.actions].find(entry => entry.identifier === "default");
        root.hidePopup(notif.id);
        // Without an action the original can simply stay, unless it is transient.
        if (!action) {
            if (notif.transient)
                notif.expire();
            return;
        }
        if (!notif.transient && !notif.resident) {
            const image = notif.image;
            root.setKept([...root.kept, root.createKept({
                id: notif.id,
                appName: notif.appName,
                appIcon: notif.appIcon,
                desktopEntry: notif.desktopEntry,
                summary: notif.summary,
                body: notif.body,
                image: picture ? "file://" + picture
                    : /^image:\/\/(?!icon\/)/.test(image) ? "" : image,
                urgency: notif.urgency,
                urls: [...(notif.hints["x-kde-urls"] ?? [])].map(String)
            })]);
        }
        action.invoke();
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

    // Popups on a monitor that lost the shell go to the center.
    Connections {
        target: Screens
        function onShownChanged() {
            for (const notif of root.notifications) {
                if (root.popupIds.includes(notif.id) && !Screens.has(root.info[notif.id]?.screen))
                    root.expirePopup(notif);
            }
        }
    }

    Connections {
        target: Config.notifications
        function onMaxPopupsChanged() {
            root.trimPopups();
        }
    }

    // Transient ones are only shown as popups, so they are gone with them.
    function hideAllPopups() {
        for (const notif of [...root.notifications]) {
            if (root.popupIds.includes(notif.id) && notif.transient)
                notif.expire();
        }
        root.setPopupIds([]);
    }
    // ---------- Clicked Popups ----------

    // ---------- Covered Corner ----------
    // On these screens a panel of the bar is open where the popups would be. So
    // they go straight to the center, critical ones wait until it is closed.
    property var coveredScreens: []
    property bool centerOpen: false         // new ones then just appear in it
    onCoveredScreensChanged: {
        for (const notif of root.notifications) {
            if (root.popupIds.includes(notif.id) && notif.urgency !== NotificationUrgency.Critical
                    && root.coveredScreens.includes(root.info[notif.id]?.screen))
                root.expirePopup(notif);
        }
    }
    // ---------- Covered Corner ----------

    // ---------- Do Not Disturb ----------
    readonly property real dndUntil: Config.notifications.doNotDisturbUntil
    readonly property bool dndOver: Config.notifications.doNotDisturb
        && dndUntil > 0 && clock.date.getTime() >= dndUntil
    onDndOverChanged: {
        if (dndOver)
            Qt.callLater(root.setDnd, false);
    }

    readonly property string dndText: {
        if (!Config.notifications.doNotDisturb)
            return "Off";
        if (dndUntil === 0)
            return "On, no limit";
        const end = new Date(dndUntil);
        return (end.toDateString() === clock.date.toDateString() ? "Until " : "Until tomorrow, ")
            + TimeText.time(end);
    }

    function setDnd(on, until = 0) {
        Config.notifications.doNotDisturbUntil = until;
        Config.notifications.doNotDisturb = on;
    }

    function toggleDnd() {
        root.setDnd(!Config.notifications.doNotDisturb);
    }

    // Ends on a full minute, because the clock only ticks then.
    function dndFor(minutes) {
        root.setDnd(true, Math.floor(Date.now() / 60000 + minutes) * 60000);
    }

    function dndUntilMorning() {
        const end = new Date();
        end.setHours(7, 0, 0, 0);
        if (end.getTime() <= Date.now())
            end.setDate(end.getDate() + 1);
        root.setDnd(true, end.getTime());
    }

    // To the next or previous quarter of an hour, at most a day ahead
    function moveDndEnd(direction) {
        const quarter = 15 * 60000;
        const start = (root.dndUntil || Date.now()) / quarter;
        const end = (direction > 0 ? Math.floor(start) + 1 : Math.ceil(start) - 1) * quarter;
        if (end <= Date.now())
            root.setDnd(false);
        else if (end < Date.now() + 24 * 3600000)
            root.setDnd(true, end);
    }

    function clearAll() {
        root.hideAllPopups();
        for (const notif of [...root.notifications])
            notif.dismiss();
    }
    // ---------- Do Not Disturb ----------

    // ---------- Queries ----------
    // Popups of one monitor, newest first.
    function popupsOn(screenName) {
        if (root.coveredScreens.includes(screenName))
            return [];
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

    // The configured monitor if the shell is on it, otherwise the focused one.
    function targetScreen() {
        return Screens.pick(Config.notifications.monitor)?.name ?? "";
    }
    // ---------- Queries ----------

    // ---------- Sound ----------
    readonly property bool soundOn: Config.notifications.sound !== "" && !Config.notifications.soundMuted

    // Whoever picks another sound wants to hear it.
    Connections {
        target: Config.notifications
        function onSoundChanged() {
            Config.notifications.soundMuted = false;
        }
    }

    function playSound() {
        const name = Config.notifications.sound;
        // Several notifications at once only make one sound.
        if (!root.soundOn || soundPause.running)
            return;
        soundPause.restart();
        Quickshell.execDetached(["pw-play", "--media-role=Notification",
            "--volume=" + Config.notifications.soundVolume / 10,
            name.startsWith("/") ? name : Quickshell.shellPath("notifications/sounds/" + name)]);
    }

    Timer {
        id: soundPause
        interval: 300
    }
    // ---------- Sound ----------

    // ---------- Hidden ----------
    // Rules from the settings, see config/Config.qml. Upper and lower case do not
    // matter.
    function isHidden(notif) {
        const same = value => String(value ?? "").trim().toLowerCase();
        const app = same(notif.appName);
        return [...(Config.notifications.hidden ?? [])].some(rule => {
            if (!same(rule?.app) || same(rule.app) !== app)
                return false;
            const text = same(rule.text);
            return same(notif.summary).startsWith(text) || same(notif.body).startsWith(text);
        });
    }
    // ---------- Hidden ----------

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
        inlineReplySupported: true

        onNotification: notif => {
            // Not tracked, so it is gone at once.
            if (!notif.lastGeneration && root.isHidden(notif))
                return;
            notif.tracked = true;

            // Carried over from before a reload: already known, do not pop up again.
            if (notif.lastGeneration)
                return;

            // Transient ones only confirm something, they are no messages.
            if (!notif.transient)
                NotificationStats.record(notif);

            // Store arrival data and drop entries of dismissed notifications.
            const info = {};
            for (const known of root.notifications) {
                if (root.info[known.id])
                    info[known.id] = root.info[known.id];
            }
            const screen = root.targetScreen();
            info[notif.id] = { time: Date.now(), screen: screen };
            saved.infoJson = JSON.stringify(info);

            // Critical notifications ignore Do Not Disturb.
            if (!Config.notifications.doNotDisturb
                    || notif.urgency === NotificationUrgency.Critical) {
                if (!root.centerOpen)
                    root.setPopupIds([...root.popupIds.filter(id => id !== notif.id), notif.id]);
                // Transient ones only confirm something, e.g. the game mode.
                if (!notif.transient && notif.urgency !== NotificationUrgency.Low
                        && !notif.hints["suppress-sound"])
                    root.playSound();
            }
            if (root.centerOpen
                    || root.coveredScreens.includes(screen) && notif.urgency !== NotificationUrgency.Critical)
                Qt.callLater(root.expirePopup, notif);
            // Deferred: the new notification joins the list after this handler.
            Qt.callLater(root.trimPopups);
        }
    }
    // ---------- Receiving ----------

    // ---------- Cleanup ----------
    Connections {
        target: server.trackedNotifications
        function onObjectRemovedPost(notif) {
            if (notif)
                root.hidePopup(notif.id);
        }
    }
    // ---------- Cleanup ----------
}

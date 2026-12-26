// NotificationStats.qml
// How many notifications arrived today, from which app and at what time. Only
// names and numbers are saved, nothing of the content, and only for today.

pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import qs.notifications

Singleton {
    id: stats

    property var saved: ({})        // { day, last, hours: [24], apps: { name: { count, icon } } }

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    function dayKey(date) {
        return Qt.formatDate(date, "yyyy-MM-dd");
    }

    readonly property var today: saved.day === dayKey(clock.date) ? saved : null
    readonly property var hours: today?.hours ?? new Array(24).fill(0)
    readonly property int total: hours.reduce((sum, count) => sum + count, 0)
    // The app with the most first
    readonly property var apps: Object.entries(today?.apps ?? {})
        .map(([name, entry]) => ({ name: name, count: entry.count, icon: entry.icon }))
        .sort((a, b) => b.count - a.count)

    function record(notif) {
        const now = new Date();
        const day = dayKey(now);
        const old = saved.day === day ? saved : { hours: new Array(24).fill(0), apps: {} };
        const hours = [...old.hours];
        hours[now.getHours()]++;
        const name = NotificationInfo.appName(notif);
        const apps = Object.assign({}, old.apps);
        apps[name] = { count: (apps[name]?.count ?? 0) + 1, icon: NotificationInfo.icon(notif) };
        saved = { day: day, last: now.getTime(), hours: hours, apps: apps };
        file.setText(JSON.stringify(saved) + "\n");
    }

    FileView {
        id: file
        path: Quickshell.statePath("notification-stats.json")
        blockLoading: true
        printErrors: false
    }

    Component.onCompleted: {
        try {
            saved = JSON.parse(file.text());
        } catch (problem) {
            // nothing counted yet
        }
    }
}

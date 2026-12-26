// NotificationStats.qml
// How many notifications arrived on each of the last seven days, from which app
// and at what time. Only names and numbers are saved, nothing of the content.

pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import qs.notifications

Singleton {
    id: stats

    // "yyyy-MM-dd" -> { hours: [24], apps: { name: { count, icon } } }
    property var days: ({})

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    function dayKey(date) {
        return Qt.formatDate(date, "yyyy-MM-dd");
    }

    readonly property string todayKey: dayKey(clock.date)
    // Of today
    readonly property var hours: days[todayKey]?.hours ?? new Array(24).fill(0)
    readonly property int total: hours.reduce((sum, count) => sum + count, 0)
    readonly property var apps: sorted(days[todayKey]?.apps)

    // The app with the most first
    function sorted(apps) {
        return Object.entries(apps ?? {})
            .map(([name, entry]) => ({ name: name, count: entry.count, icon: entry.icon }))
            .sort((a, b) => b.count - a.count);
    }

    // Today and the six days before
    function recent(all) {
        const now = new Date();
        const kept = {};
        for (let back = 0; back < 7; back++) {
            const key = dayKey(new Date(now.getFullYear(), now.getMonth(), now.getDate() - back, 12));
            if (all[key])
                kept[key] = all[key];
        }
        return kept;
    }

    function record(notif) {
        const now = new Date();
        const day = dayKey(now);
        const old = days[day] ?? { hours: new Array(24).fill(0), apps: {} };
        const hours = [...old.hours];
        hours[now.getHours()]++;
        const name = NotificationInfo.appName(notif);
        const apps = Object.assign({}, old.apps);
        apps[name] = { count: (apps[name]?.count ?? 0) + 1, icon: NotificationInfo.icon(notif) };
        days = recent(Object.assign({}, days, { [day]: { hours: hours, apps: apps } }));
        file.setText(JSON.stringify({ days: days }) + "\n");
    }

    FileView {
        id: file
        path: Quickshell.statePath("notification-stats.json")
        blockLoading: true
        printErrors: false
    }

    Component.onCompleted: {
        try {
            const saved = JSON.parse(file.text());
            // Older files hold only one day.
            days = recent(saved.days
                ?? { [saved.day]: { hours: saved.hours, apps: saved.apps } });
        } catch (problem) {
            // nothing counted yet
        }
    }
}

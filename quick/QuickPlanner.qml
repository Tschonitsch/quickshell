// QuickPlanner.qml
// Second tab of the quick menu: calendar, the appointments of the chosen day
// with the notes, the clipboard and a button for the dashboard.

import QtQuick
import qs.quick
import qs.settings.controls
import qs.settings.panels

Item {
    id: planner
    signal closeRequested()
    signal dashboardRequested()
    readonly property int gap: 14
    property date day: new Date()

    MonthCalendar {
        id: calendar
        width: parent.width
        wheel: true
        selected: planner.day
        onDayClicked: day => {
            planner.day = day;
            entries.focusInput();
        }
    }

    DayEntries {
        id: entries
        anchors {
            top: calendar.bottom
            topMargin: planner.gap
        }
        width: parent.width
        height: Math.round((dashboard.y - y - 2 * planner.gap) * 0.55)
        radius: calendar.radius
        day: planner.day
    }

    QuickClipboard {
        anchors {
            top: entries.bottom
            topMargin: planner.gap
            bottom: dashboard.top
            bottomMargin: planner.gap
        }
        width: parent.width
        onCopied: planner.closeRequested()
    }

    // ---------- Dashboard ----------
    // The large calendar with weather and world clock
    SettingsButton {
        id: dashboard
        anchors.bottom: parent.bottom
        width: parent.width
        height: 40
        text: "\uf0e4  Open dashboard"
        onClicked: planner.dashboardRequested()
    }
}

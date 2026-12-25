// DashboardPanel.qml
// Clock with globe and calendar on the left, weather and the appointments of the chosen
// day on the right. In a narrow window everything is in one column.

import QtQuick
import Quickshell
import qs.settings.controls
import qs.settings.panels

Item {
    id: panel
    readonly property int gap: 12
    readonly property bool wide: width >= 780
    // Room below the heading of the window
    readonly property int available: (Window.height || 846) - 92
    property date day: new Date()

    implicitHeight: wide ? Math.max(left.height, right.height) : right.y + right.height

    // ---------- Clock and Calendar ----------
    Column {
        id: left
        width: panel.wide ? Math.min(420, Math.round((panel.width - panel.gap) * 0.37)) : panel.width
        spacing: panel.gap

        ClockPanel {
            width: parent.width
            height: panel.wide ? Math.max(300, Math.min(width + 60, panel.available - calendar.height - panel.gap)) : 400
        }

        MonthCalendar {
            id: calendar
            width: parent.width
            radius: entries.radius
            selected: panel.day
            onDayClicked: day => {
                panel.day = day;
                entries.focusInput();
            }
        }
    }

    // ---------- Weather and Appointments ----------
    Column {
        id: right
        x: panel.wide ? left.width + panel.gap : 0
        y: panel.wide ? 0 : left.height + panel.gap
        width: panel.width - x
        spacing: panel.gap

        WeatherPanel {
            id: weather
            width: parent.width
        }

        DayEntries {
            id: entries
            width: parent.width
            // Ends together with the calendar
            height: panel.wide ? Math.max(130, left.height - weather.height - panel.gap) : 180
            day: panel.day
        }
    }
}

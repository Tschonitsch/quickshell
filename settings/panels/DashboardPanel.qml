// DashboardPanel.qml
// Clock with globe and calendar on the left, weather and the appointments of the chosen
// day on the right. In a narrow window everything is in one column.
// The card of the day has a fixed height with room for five notes and more, the
// calendar, with this month and the next, fills the rest of the left column.

// ---------- Imports ----------
import QtQuick
import Quickshell
import qs.settings.panels
// ---------- Imports ----------

Item {
    // ---------- Properties ----------
    id: panel
    readonly property int gap: 12
    readonly property bool wide: width >= 780
    property date day: new Date()

    implicitHeight: wide ? Math.max(left.height, right.height) : right.y + right.height
    // ---------- Properties ----------

    // ---------- Clock and Calendar ----------
    Column {
        id: left
        width: panel.wide ? Math.min(420, Math.round((panel.width - panel.gap) * 0.37)) : panel.width
        spacing: panel.gap

        ClockPanel {
            id: clockCard
            width: parent.width
            height: panel.wide ? Math.floor(Math.max(300, Math.min(width + 60,
                right.height - calendar.frameHeight - 6 * calendar.months * 28 - panel.gap)))
                : 400
        }

        MonthCalendar {
            id: calendar
            width: parent.width
            months: 2
            // Whole pixels, or the lines of the entries blur and seem to jump.
            // What is left over goes below the last week.
            readonly property real room: right.height - clockCard.height - panel.gap
            cellHeight: panel.wide ? Math.max(28, Math.min(48, Math.floor((room - frameHeight) / (6 * months)))) : 32
            height: panel.wide ? Math.max(room, frameHeight + 6 * months * cellHeight) : implicitHeight
            radius: entries.radius
            selected: panel.day
            onDayClicked: day => {
                panel.day = day;
                entries.focusInput();
            }
        }
    }
    // ---------- Clock and Calendar ----------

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
            height: 480
            day: panel.day
        }
    }
    // ---------- Weather and Appointments ----------
}

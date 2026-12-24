// DashboardPanel.qml
// Clock, calendar and weather on one page. The weather is last, because it
// grows when its data arrives and would move everything below.

import QtQuick
import qs.settings.controls
import qs.settings.panels

Column {
    spacing: 24

    // ---------- Clock ----------
    SettingsSection {
        title: "Clock"

        ClockPanel {
            width: parent.width
            // Grows with the window, the calendar stays partly visible below.
            height: Math.max(420, Math.min(720, (Window.height || 960) - 320))
        }
    }

    // ---------- Calendar ----------
    SettingsSection {
        title: "Calendar"

        CalendarPanel {
            width: parent.width
        }
    }

    // ---------- Weather ----------
    SettingsSection {
        title: "Weather"

        WeatherPanel {
            width: parent.width
        }
    }
}

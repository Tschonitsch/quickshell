// ClockGroup.qml
// Time. Clicking opens the clock of the settings window.

import QtQuick
import Quickshell
import qs

BarButton {
    id: group
    signal clockRequested()

    text: Qt.formatDateTime(clock.date, "HH:mm")
    color: Theme.text
    onClicked: clockRequested()

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }
}

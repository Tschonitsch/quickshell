// ClockGroup.qml
// Time and date in the middle of the bar.

import QtQuick
import Quickshell
import qs

BarButton {
    id: group
    textWidth: row.width
    padding: 14

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    Row {
        id: row
        anchors.centerIn: parent
        spacing: 10

        BarText {
            id: time
            text: Qt.formatDateTime(clock.date, "HH:mm")
            color: Theme.text
            renderType: Text.NativeRendering
            font.pixelSize: Theme.fontSizeNormal + 3
            font.weight: Font.Bold
        }

        BarText {
            anchors.baseline: time.baseline
            text: clock.date.toLocaleDateString(Qt.locale("en_US"), "ddd d")
            color: Theme.textMuted
            renderType: Text.NativeRendering
            font.pixelSize: Theme.fontSizeNormal
        }
    }
}

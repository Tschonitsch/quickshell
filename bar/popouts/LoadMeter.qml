// LoadMeter.qml
// Large ring with the load of one part of the computer, below it the name and
// a note, e.g. the temperature.

import QtQuick
import qs
import qs.bar
import qs.settings.controls

Column {
    id: meter
    property string icon
    property string label
    property string note
    property real fraction: -1          // 0 to 1, below 0: unknown
    readonly property int percent: Math.round(fraction * 100)
    readonly property color ink: percent >= 90 ? Theme.error : Theme.accent
    spacing: 3

    // ---------- Ring ----------
    LoadRing {
        id: ring
        anchors.horizontalCenter: parent.horizontalCenter
        width: Math.min(meter.width - 20, 158)
        height: width
        thickness: 13
        icon: meter.icon
        iconSize: 24
        iconOffset: -32
        fraction: meter.fraction
        color: meter.ink

        SettingsText {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: 12
            text: meter.fraction >= 0 ? meter.percent : "–"
            font.pixelSize: 42
            font.weight: Font.Bold
        }
    }

    // ---------- Name ----------
    Item {
        width: 1
        height: 10
    }

    SettingsText {
        anchors.horizontalCenter: parent.horizontalCenter
        text: meter.label
        font.pixelSize: Theme.fontSizeLarge
        font.weight: Font.Bold
    }

    SettingsText {
        anchors.horizontalCenter: parent.horizontalCenter
        text: meter.note
        color: Theme.textMuted
        font.pixelSize: Theme.fontSizeSmall
    }
}

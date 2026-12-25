// LoadButton.qml
// Load of one part of the computer: icon in a ring and the value in percent.
// The panel shows more about it.

import QtQuick
import qs
import qs.bar.popouts

BarButton {
    id: button
    required property var load           // SystemLoad, null while the bar is hidden
    required property string kind       // "cpu", "gpu" or "memory"
    property string icon
    readonly property real fraction: load?.[kind] ?? -1
    readonly property int percent: Math.round(fraction * 100)
    readonly property color ink: percent >= 90 ? Theme.error : Theme.accent

    padding: 7
    // Room for two digits, so the bar rarely moves
    textWidth: ring.width + 6 + Math.max(digits.width, number.implicitWidth)

    TextMetrics {
        id: digits
        font: number.font
        text: "00"
    }

    LoadRing {
        id: ring
        x: button.padding
        anchors.verticalCenter: parent.verticalCenter
        icon: button.icon
        fraction: button.fraction
        color: button.ink
    }

    BarText {
        id: number
        anchors {
            left: ring.right
            leftMargin: 6
            verticalCenter: parent.verticalCenter
        }
        text: button.fraction >= 0 ? button.percent : "–"
        color: button.ink
    }

    details: Component {
        LoadPopout {
            load: button.load
            kind: button.kind
            icon: button.icon
        }
    }
}

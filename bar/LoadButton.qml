// LoadButton.qml
// Load of one part of the computer: icon in a ring that shows it.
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

    ringed: true
    text: icon
    ringFraction: fraction
    color: percent >= 90 ? Theme.error : Theme.accent
    details: Component {
        LoadPopout {
            load: button.load
            kind: button.kind
            icon: button.icon
        }
    }
}

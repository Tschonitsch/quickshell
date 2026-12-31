// LoadButton.qml
// Load of one part of the computer: its icon, red when it is nearly
// full. The panel shows more about it.

// ---------- Imports ----------
import QtQuick
import qs
import qs.bar.popouts
// ---------- Imports ----------

BarButton {
    // ---------- Properties ----------
    id: button
    required property var load           // SystemLoad, null while the bar is hidden
    required property string kind       // "cpu", "gpu" or "memory"
    property string icon
    readonly property real fraction: load?.[kind] ?? -1
    readonly property int percent: Math.round(fraction * 100)

    symbol: true
    ringFraction: fraction
    status: fraction >= 0 ? percent : ""
    text: icon
    color: percent >= 90 ? Theme.error : Theme.accent
    // ---------- Properties ----------
    // ---------- Details ----------
    details: Component {
        LoadPopout {
            load: button.load
            kind: button.kind
            icon: button.icon
        }
    }
    // ---------- Details ----------
}

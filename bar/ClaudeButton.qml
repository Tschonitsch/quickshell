// ClaudeButton.qml
// How much of the 5-hour limit of Claude is used, also as a ring. Hidden while it is unknown.

// ---------- Imports ----------
import QtQuick
import qs
import qs.settings.panels
import qs.bar.popouts
// ---------- Imports ----------

BarButton {
    // ---------- Properties ----------
    id: button
    readonly property int percent: ClaudeUsage.session?.percent ?? 0

    visible: ClaudeUsage.session !== null
    symbol: true
    ringFraction: percent / 100
    status: percent
    text: "\udb81\udea9"
    color: percent >= 90 ? Theme.error : Theme.accent
    details: Component { ClaudePopout {} }
    // ---------- Properties ----------
}

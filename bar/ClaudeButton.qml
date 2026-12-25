// ClaudeButton.qml
// How much of the 5-hour limit of Claude is used. Hidden while it is unknown.

import QtQuick
import qs
import qs.settings.panels
import qs.bar.popouts

BarButton {
    id: button
    readonly property int percent: ClaudeUsage.session?.percent ?? 0
    readonly property int gap: 7

    visible: ClaudeUsage.session !== null
    text: "\udb81\udea9"
    textAlignment: Text.AlignLeft
    textWidth: icon.implicitWidth + gap + value.implicitWidth
    color: value.color
    details: Component { ClaudePopout {} }

    // Only for its width
    BarText {
        id: icon
        visible: false
        text: button.text
        font.pixelSize: button.pixelSize
    }

    BarText {
        id: value
        x: button.padding + icon.implicitWidth + button.gap
        height: parent.height
        text: button.percent + "%"
        color: button.percent >= 90 ? Theme.error : Theme.accent
        renderType: Text.NativeRendering
        font.pixelSize: Theme.fontSizeNormal
        font.weight: Font.Medium
    }
}

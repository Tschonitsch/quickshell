// BarPage.qml
// Content of the panel below the bar. There are two of them, so the content that
// was left can fade out while the panel already moves on.

// ---------- Imports ----------
import QtQuick
// ---------- Imports ----------

Loader {
    // ---------- Properties ----------
    id: page
    required property Item panel        // BarPopout
    property bool current: false

    // In the middle of the panel, without the parts over the frame
    x: panel.leftOver + (panel.area.width - panel.leftOver - panel.rightOver - width) / 2
    // Attached to the lower edge, so it slides out of the bar. Once open it
    // stays where it is when its height changes, e.g. for a list.
    y: panel.settled ? panel.padding : panel.area.height - height - panel.padding
    enabled: current
    opacity: current ? 1 : 0
    // ---------- Properties ----------

    // ---------- Fading ----------
    // The new content only appears once the old one is gone, so the two are
    // never read on top of each other.
    Behavior on opacity {
        id: fading

        SequentialAnimation {
            PauseAnimation { duration: fading.targetValue > 0 ? page.panel.fadeOut : 0 }
            NumberAnimation {
                duration: fading.targetValue > 0
                    ? page.panel.duration - page.panel.fadeOut : page.panel.fadeOut
            }
        }
    }
    // ---------- Fading ----------

    // ---------- On Opacity Changed ----------
    // The content that was left is removed once it is gone.
    onOpacityChanged: {
        if (opacity === 0 && !current)
            sourceComponent = null;
    }
    // ---------- On Opacity Changed ----------
}

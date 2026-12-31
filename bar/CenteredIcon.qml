// CenteredIcon.qml
// Icon in the horizontal middle of its parent. The font leaves uneven space left
// and right of its icons, so the middle of what is visible is placed there, not
// that of the text. Measured much larger, because the result is rounded to whole
// pixels.

// ---------- Imports ----------
import QtQuick
// ---------- Imports ----------

BarText {
    // ---------- Properties ----------
    id: glyph
    readonly property rect ink: shape.tightBoundingRect
    x: (parent?.width ?? 0) / 2 - (ink.x + ink.width / 2) / shape.factor
    // ---------- Properties ----------

    // ---------- Icon Shape ----------
    TextMetrics {
        id: shape
        readonly property int factor: 20
        font.family: glyph.font.family
        font.pixelSize: glyph.font.pixelSize * factor
        text: glyph.text
    }
    // ---------- Icon Shape ----------
}

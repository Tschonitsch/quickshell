// SpanLines.qml
// Lines of the entries that stand on several days in a row, for one day of a
// calendar. They run to the edges of the day, so those of days side by side
// connect. Put it over the whole day.
// The first line is in the accent color, a second one above it is grey.

import QtQuick
import qs
import qs.calendar

Item {
    id: lines
    property date date
    property real marked: 0         // width of an accent background in the middle
    // Background or outline of today and of the chosen day. The line leaves a gap
    // on both sides of its edge, so the two never run into each other.
    property Rectangle outline: null
    property real base: height      // where the mark of a day ends, the line is above
    readonly property int gap: 2
    // Where a week or a month breaks off, the line is seen to end there too.
    readonly property bool opens: date.getDay() === 1 || date.getDate() === 1
    readonly property bool closes: date.getDay() === 0
        || new Date(date.getFullYear(), date.getMonth(), date.getDate() + 1, 12).getDate() === 1

    Repeater {
        // Two lines fit below the number.
        model: (Calcurse.spans[Calcurse.key(lines.date)] ?? []).filter(span => span.lane < 2)

        Rectangle {
            id: line
            required property var modelData
            readonly property int inset: 8          // where it begins or ends
            x: modelData.before ? 0 : inset
            y: lines.base - 8 - modelData.lane * 5
            // A pixel into the next day, so no seam shows between the two.
            width: lines.width - x + (!modelData.after ? -inset : lines.closes ? 0 : 1)
            height: 4
            topLeftRadius: modelData.before && !lines.opens ? 0 : height / 2
            bottomLeftRadius: topLeftRadius
            topRightRadius: modelData.after && !lines.closes ? 0 : height / 2
            bottomRightRadius: topRightRadius
            color: modelData.lane === 0 ? Theme.accent : Theme.textMuted

            // The gap: the color of the card around the edge of the mark, and the
            // outline again in the middle of it.
            Item {
                id: cut
                anchors.fill: parent
                visible: lines.outline !== null
                clip: true
                readonly property int stroke: lines.outline?.border.width ?? 0

                Rectangle {
                    x: (lines.outline?.x ?? 0) - line.x - lines.gap
                    y: (lines.outline?.y ?? 0) - line.y - lines.gap
                    width: (lines.outline?.width ?? 0) + 2 * lines.gap
                    height: (lines.outline?.height ?? 0) + 2 * lines.gap
                    radius: (lines.outline?.radius ?? 0) + lines.gap
                    // Inside an outline nothing stays, a short piece is drawn
                    // again below. Around a filled mark only outside of it.
                    color: cut.stroke > 0 ? Theme.surface : "transparent"
                    border.width: cut.stroke > 0 ? 0 : lines.gap
                    border.color: Theme.surface
                }

                Rectangle {
                    x: (lines.outline?.x ?? 0) - line.x
                    y: (lines.outline?.y ?? 0) - line.y
                    width: lines.outline?.width ?? 0
                    height: lines.outline?.height ?? 0
                    radius: lines.outline?.radius ?? 0
                    color: "transparent"
                    visible: cut.stroke > 0
                    border.width: cut.stroke
                    border.color: Theme.accent
                }
            }

            // The piece inside the mark, with ends of its own that clear the
            // corners. Dark on the filled day.
            Rectangle {
                readonly property real edge: (lines.width - lines.marked) / 2 + Theme.corner(6)
                x: Math.max(0, edge - line.x)
                width: Math.max(0, Math.min(line.width, lines.width - edge - line.x) - x)
                height: parent.height
                radius: Theme.corner(height / 2)
                visible: lines.marked > 0
                color: cut.stroke > 0 ? line.color : Theme.accentText
            }
        }
    }
}

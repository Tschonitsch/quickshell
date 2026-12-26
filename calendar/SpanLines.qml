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
            y: lines.height - 7 - modelData.lane * 5
            // A pixel into the next day, so no seam shows between the two.
            width: lines.width - x + (!modelData.after ? -inset : lines.closes ? 0 : 1)
            height: 4
            topLeftRadius: modelData.before && !lines.opens ? 0 : height / 2
            bottomLeftRadius: topLeftRadius
            topRightRadius: modelData.after && !lines.closes ? 0 : height / 2
            bottomRightRadius: topRightRadius
            color: modelData.lane === 0 ? Theme.accent : Theme.textMuted

            // Stays visible on the accent background of the day.
            Rectangle {
                x: Math.max(0, (lines.width - lines.marked) / 2 - line.x)
                width: Math.max(0, Math.min(line.width, (lines.width + lines.marked) / 2 - line.x) - x)
                height: parent.height
                // Round where the line itself ends.
                topLeftRadius: x === 0 ? line.topLeftRadius : 0
                bottomLeftRadius: topLeftRadius
                topRightRadius: x + width === line.width ? line.topRightRadius : 0
                bottomRightRadius: topRightRadius
                visible: lines.marked > 0
                color: Theme.accentText
            }
        }
    }
}

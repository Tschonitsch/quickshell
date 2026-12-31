// SpanLines.qml
// Lines of the entries that stand on several days in a row, for one day of a
// calendar. They run to the edges of the day, so those of days side by side
// connect. Put it over the whole day.
// The first line is in the accent color, a second one above it is grey.

// ---------- Imports ----------
import QtQuick
import qs
import qs.calendar
// ---------- Imports ----------

Item {
    // ---------- Properties ----------
    id: lines
    property date date
    // Background or outline of today and of the chosen day. The line leaves a gap
    // on both sides of its edge, so the two never run into each other.
    property Rectangle outline: null
    property real base: height      // where the mark of a day ends, the line is above
    readonly property int gap: 2
    // Where a week or a month breaks off, the line is seen to end there too.
    // A single week runs on into the next month.
    property bool monthly: true
    readonly property bool opens: date.getDay() === 1 || monthly && date.getDate() === 1
    readonly property bool closes: date.getDay() === 0
        || monthly && new Date(date.getFullYear(), date.getMonth(), date.getDate() + 1, 12).getDate() === 1
    // ---------- Properties ----------

    // ---------- Line ----------
    Repeater {
        // ---------- Properties ----------
        // Two lines fit below the number.
        model: (Calcurse.spans[Calcurse.key(lines.date)] ?? []).filter(span => span.lane < 2)
        // ---------- Properties ----------

        // ---------- Line ----------
        Rectangle {
            // ---------- Properties ----------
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
            // ---------- Properties ----------

            // ---------- Gap Ring ----------
            // The gap: a ring in the color of the card around the mark and one
            // in the color of its inside, so the line is cut along the corners
            // on both sides of the edge. The outline is drawn again between them.
            Item {
                anchors.fill: parent
                visible: lines.outline !== null
                clip: true

                Item {
                    id: mark
                    x: (lines.outline?.x ?? 0) - line.x
                    y: (lines.outline?.y ?? 0) - line.y
                    width: lines.outline?.width ?? 0
                    height: lines.outline?.height ?? 0
                    readonly property real radius: lines.outline?.radius ?? 0
                    readonly property int stroke: lines.outline?.border.width ?? 0
                    readonly property color fill: lines.outline?.color ?? "transparent"

                    // Dark on the filled day. It ends between the two cuts.
                    Rectangle {
                        visible: mark.stroke === 0
                        x: lines.gap + 1
                        width: parent.width - 2 * x
                        height: parent.height
                        color: Theme.accentText
                    }

                    Rectangle {
                        anchors {
                            fill: parent
                            margins: -lines.gap
                        }
                        radius: mark.radius + lines.gap
                        color: "transparent"
                        border.width: lines.gap
                        border.color: Theme.surface
                    }

                    Rectangle {
                        anchors.fill: parent
                        radius: mark.radius
                        color: "transparent"
                        border.width: mark.stroke + lines.gap
                        border.color: mark.fill.a > 0 ? mark.fill : Theme.surface
                    }

                    Rectangle {
                        visible: mark.stroke > 0
                        anchors.fill: parent
                        radius: mark.radius
                        color: "transparent"
                        border.width: mark.stroke
                        border.color: Theme.accent
                    }
                }
            }
            // ---------- Gap Ring ----------
        }
        // ---------- Line ----------
    }
    // ---------- Line ----------
}

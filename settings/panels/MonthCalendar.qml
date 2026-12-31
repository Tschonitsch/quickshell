// MonthCalendar.qml
// One month or several below each other at a glance, weeks start on Monday. Up
// to three dots in the corner of a day are its appointments in calcurse, lines
// are entries on several days, see SpanLines.qml. Used by the dashboard page.

// ---------- Imports ----------
import QtQuick
import Quickshell
import qs
import qs.calendar
import qs.quick
import qs.settings.controls
// ---------- Imports ----------

Rectangle {
    // ---------- Properties ----------
    id: card
    property string title       // for the search of the settings
    title: "Calendar"
    property var selected: null             // outlined day
    property bool wheel: false              // the mouse wheel changes the month
    signal dayClicked(date day)
    readonly property int padding: 14
    property int months: 1
    property int cellHeight: 30            // the dashboard fits it to its height
    // All but the weeks
    readonly property int frameHeight: months * (32 + 6 + 20) + (months - 1) * 6 + 2 * padding - 4
    readonly property var names: Qt.locale("en_US")

    implicitHeight: content.height + 2 * padding - 4
    height: implicitHeight
    radius: Theme.corner(20)
    color: Theme.surface
    // ---------- Properties ----------

    // ---------- Month ----------
    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    property int offset: 0      // months from the current one
    // Always at noon, so daylight saving never moves a date to another day.
    readonly property date first: new Date(clock.date.getFullYear(), clock.date.getMonth() + offset, 1, 12)

    function month(number) {                // 0 is the first one shown
        return new Date(first.getFullYear(), first.getMonth() + number, 1, 12);
    }

    function cell(month, index) {
        return new Date(month.getFullYear(), month.getMonth(), 1 - (month.getDay() + 6) % 7 + index, 12);
    }

    WheelSteps {
        enabled: card.wheel
        onStepped: steps => card.offset -= steps
    }

    Column {
        // ---------- Properties ----------
        id: content
        x: card.padding
        y: card.padding - 4
        width: parent.width - 2 * card.padding
        spacing: 6
        // ---------- Properties ----------

        // ---------- Section ----------
        Repeater {
            // ---------- Properties ----------
            model: card.months
            // ---------- Properties ----------

            // ---------- Section ----------
            Column {
                // ---------- Properties ----------
                id: section
                required property int index
                readonly property date first: card.month(index)
                width: content.width
                spacing: 6
                // ---------- Properties ----------

                // ---------- Name and Navigation ----------
                Item {
                    width: parent.width
                    height: 32

                    SettingsText {
                        anchors.verticalCenter: parent.verticalCenter
                        text: card.names.standaloneMonthName(section.first.getMonth()) + " " + section.first.getFullYear()
                        color: Theme.accent
                        font.weight: Font.Bold
                    }

                    Row {
                        visible: section.index === 0        // moves all months
                        anchors.right: parent.right
                        spacing: 6

                        SettingsButton {
                            visible: card.offset !== 0
                            text: "Today"
                            onClicked: card.offset = 0
                        }

                        SettingsButton {
                            text: "\uf104"
                            onClicked: card.offset--
                        }

                        SettingsButton {
                            text: "\uf105"
                            onClicked: card.offset++
                        }
                    }
                }

                Grid {
                    // ---------- Properties ----------
                    id: grid
                    columns: 7
                    // ---------- Properties ----------

                    // ---------- Weekdays ----------
                    Repeater {
                        model: [1, 2, 3, 4, 5, 6, 0]

                        SettingsText {
                            required property int modelData
                            width: content.width / 7
                            height: 20
                            horizontalAlignment: Text.AlignHCenter
                            text: card.names.standaloneDayName(modelData, Locale.ShortFormat)
                            color: Theme.textMuted
                            font.pixelSize: Theme.fontSizeSmall
                        }
                    }
                    // ---------- Weekdays ----------

                    // ---------- Days ----------
                    Repeater {
                        // ---------- Properties ----------
                        model: 42       // six weeks, so the height never changes
                        // ---------- Properties ----------

                        // ---------- Day ----------
                        Item {
                            // ---------- Properties ----------
                            id: day
                            required property int index
                            readonly property date date: card.cell(section.first, index)
                            readonly property bool outside: date.getMonth() !== section.first.getMonth()
                            readonly property bool isToday: date.toDateString() === clock.date.toDateString()
                            readonly property bool isSelected: date.toDateString() === card.selected?.toDateString()
                            width: content.width / 7
                            height: card.cellHeight
                            // With several months the days around one would show twice.
                            opacity: outside && card.months > 1 ? 0 : 1
                            enabled: opacity > 0
                            // ---------- Properties ----------

                            // ---------- Highlight ----------
                            Rectangle {
                                id: highlight
                                anchors.centerIn: parent
                                width: Math.max(36, Math.min(parent.width - 4, parent.height - 4))
                                height: Math.min(parent.height, width)
                                radius: Theme.corner(12)
                                color: day.isToday ? Theme.accent : dayMouse.containsMouse ? Theme.hovered(Theme.surface) : "transparent"
                                border.width: day.isSelected && !day.isToday ? 2 : 0
                                border.color: Theme.accent
                            }
                            // ---------- Highlight ----------

                            // ---------- Day Number ----------
                            SettingsText {
                                anchors.centerIn: parent
                                text: day.date.getDate()
                                color: day.isToday ? Theme.accentText : Theme.text
                                opacity: day.isToday || !day.outside ? 1 : 0.35
                                font.pixelSize: card.cellHeight < 44 ? Theme.fontSizeSmall : Theme.fontSizeLarge
                                font.weight: day.isToday ? Font.Bold : Font.Normal
                            }
                            // ---------- Day Number ----------

                            // ---------- Span Lines ----------
                            SpanLines {
                                anchors.fill: parent
                                date: day.date
                                outline: day.isToday || day.isSelected ? highlight : null
                                base: (day.height + Math.min(day.height, day.markSize)) / 2
                            }
                            // ---------- Span Lines ----------

                            // ---------- Properties ----------
                            // Appointments of this day alone are dots in the upper right
                            // corner, those on several days have a line below instead.
                            readonly property var spanned: Calcurse.spans[Calcurse.key(date)] ?? []
                            readonly property real markSize: Math.max(36, Math.min(width - 4, height - 4))
                            // ---------- Properties ----------
                            // ---------- Entry Dots ----------
                            Row {
                                x: (day.width + day.markSize) / 2 - width - 3
                                y: (day.height - Math.min(day.height, day.markSize)) / 2 + 3
                                spacing: 2

                                Repeater {
                                    model: Math.min(3, Calcurse.on(day.date)
                                        .filter(entry => !day.spanned.some(span => span.text === entry.text)).length)

                                    Rectangle {
                                        width: 4
                                        height: 4
                                        radius: 2
                                        color: day.isToday ? Theme.accentText : Theme.accent
                                    }
                                }
                            }
                            // ---------- Entry Dots ----------

                            // ---------- Day Mouse ----------
                            MouseArea {
                                id: dayMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: card.dayClicked(day.date)
                            }
                            // ---------- Day Mouse ----------
                        }
                        // ---------- Day ----------
                    }
                    // ---------- Days ----------
                }
                // ---------- Name and Navigation ----------
            }
            // ---------- Section ----------
        }
        // ---------- Section ----------
    }
    // ---------- Month ----------
}

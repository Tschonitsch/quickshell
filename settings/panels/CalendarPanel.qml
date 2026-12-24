// CalendarPanel.qml
// Month view with ISO week numbers, weeks start on Monday. Clicking a day shows
// its details and note below, days with a note have a dot.

import QtQuick
import Quickshell
import qs
import qs.settings.controls
import qs.settings.panels

Column {
    id: panel
    spacing: 12

    // ---------- Options ----------
    readonly property int weekColumn: 52
    readonly property int cellHeight: 58
    readonly property var names: Qt.locale("en_US")

    // ---------- Dates ----------
    // Always at noon, so daylight saving never moves a date to another day.
    function day(year, month, date) {
        return new Date(year, month, date, 12);
    }

    // Key of the notes, e.g. 2026-12-24
    function dayKey(date) {
        return date.getFullYear() + "-" + String(date.getMonth() + 1).padStart(2, "0")
            + "-" + String(date.getDate()).padStart(2, "0");
    }

    function sameDay(a, b) {
        return a.toDateString() === b.toDateString();
    }

    function dayOfYear(date) {
        return Math.round((date - day(date.getFullYear(), 0, 1)) / 86400000) + 1;
    }

    // ISO 8601: the Thursday of a week decides which year the week belongs to.
    function weekNumber(date) {
        const thursday = day(date.getFullYear(), date.getMonth(),
            date.getDate() + 3 - (date.getDay() + 6) % 7);
        return Math.floor((dayOfYear(thursday) - 1) / 7) + 1;
    }

    // ---------- State ----------
    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    readonly property date today: day(clock.date.getFullYear(), clock.date.getMonth(), clock.date.getDate())
    property date selected: today
    property int year: today.getFullYear()
    property int month: today.getMonth()        // 0 is January
    readonly property date firstCell: {
        const first = day(year, month, 1);
        return day(year, month, 1 - (first.getDay() + 6) % 7);
    }

    function cell(index) {
        return day(firstCell.getFullYear(), firstCell.getMonth(), firstCell.getDate() + index);
    }

    function select(date) {
        selected = date;
        year = date.getFullYear();
        month = date.getMonth();
    }

    function moveMonth(step) {
        const target = day(year, month + step, 1);
        year = target.getFullYear();
        month = target.getMonth();
    }

    // ---------- Month ----------
    Rectangle {
        width: parent.width
        height: monthContent.height + 36
        radius: Theme.corner(24)
        color: Theme.surface

        Column {
            id: monthContent
            x: 20
            y: 16
            width: parent.width - 40
            spacing: 12

            // ---------- Month Name and Navigation ----------
            Item {
                width: parent.width
                height: 32

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: panel.names.standaloneMonthName(panel.month) + " " + panel.year
                    color: Theme.accent
                    font.family: Theme.fontMono
                    font.pixelSize: Theme.fontSizeXL
                    font.weight: Font.Bold
                }

                Row {
                    anchors.right: parent.right
                    spacing: 6

                    SettingsButton {
                        text: "\uf104"
                        onClicked: panel.moveMonth(-1)
                    }

                    SettingsButton {
                        text: "Today"
                        onClicked: panel.select(panel.today)
                    }

                    SettingsButton {
                        text: "\uf105"
                        onClicked: panel.moveMonth(1)
                    }
                }
            }

            // ---------- Weekdays ----------
            Row {
                Repeater {
                    model: ["Week", 1, 2, 3, 4, 5, 6, 7]

                    Text {
                        required property var modelData
                        required property int index
                        width: index === 0 ? panel.weekColumn : grid.cellWidth
                        horizontalAlignment: Text.AlignHCenter
                        text: index === 0 ? modelData
                            : panel.names.standaloneDayName(modelData % 7, Locale.ShortFormat)
                        color: Theme.textMuted
                        font.family: Theme.fontMono
                        font.pixelSize: Theme.fontSizeSmall
                        font.weight: Font.DemiBold
                    }
                }
            }

            // ---------- Weeks and Days ----------
            Row {
                Column {
                    Repeater {
                        model: 6

                        Text {
                            required property int index
                            width: panel.weekColumn
                            height: panel.cellHeight
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                            text: panel.weekNumber(panel.cell(index * 7))
                            color: Theme.textMuted
                            font.family: Theme.fontMono
                            font.pixelSize: Theme.fontSizeSmall
                        }
                    }
                }

                Grid {
                    id: grid
                    readonly property real cellWidth: (monthContent.width - panel.weekColumn) / 7
                    columns: 7

                    Repeater {
                        model: 42       // six weeks, so the height never changes

                        Item {
                            id: dayCell
                            required property int index
                            readonly property date date: panel.cell(index)
                            readonly property bool isToday: panel.sameDay(date, panel.today)
                            readonly property bool isSelected: panel.sameDay(date, panel.selected)
                            readonly property bool inMonth: date.getMonth() === panel.month

                            width: grid.cellWidth
                            height: panel.cellHeight

                            Rectangle {
                                anchors {
                                    fill: parent
                                    margins: 3
                                }
                                radius: Theme.corner(18)
                                color: dayCell.isToday ? Theme.accent
                                    : dayMouse.containsMouse ? Theme.surfaceHi : "transparent"
                                border.width: dayCell.isSelected && !dayCell.isToday ? 2 : 0
                                border.color: Theme.accent
                            }

                            Text {
                                anchors.centerIn: parent
                                text: dayCell.date.getDate()
                                color: dayCell.isToday ? Theme.accentText : Theme.text
                                opacity: dayCell.inMonth || dayCell.isToday ? 1 : 0.35
                                font.family: Theme.fontMono
                                font.pixelSize: Theme.fontSizeLarge
                                font.weight: dayCell.isToday ? Font.Bold : Font.Normal
                            }

                            // Has a note
                            Rectangle {
                                anchors {
                                    horizontalCenter: parent.horizontalCenter
                                    bottom: parent.bottom
                                    bottomMargin: 9
                                }
                                visible: CalendarNotes.notes[panel.dayKey(dayCell.date)] !== undefined
                                width: 6
                                height: 6
                                radius: 3
                                color: dayCell.isToday ? Theme.accentText : Theme.accent
                            }

                            MouseArea {
                                id: dayMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    panel.select(dayCell.date);
                                    editor.forceActiveFocus();
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    // ---------- Selected Day ----------
    SettingsCard {
        id: dayDetails
        readonly property int distance: Math.round((panel.selected - panel.today) / 86400000)
        title: panel.names.dayName(panel.selected.getDay()) + ", " + panel.selected.getDate() + " "
            + panel.names.monthName(panel.selected.getMonth()) + " " + panel.selected.getFullYear()

        Text {
            text: [
                dayDetails.distance === 0 ? "Today"
                    : dayDetails.distance === 1 ? "Tomorrow"
                    : dayDetails.distance === -1 ? "Yesterday"
                    : dayDetails.distance > 0 ? "In " + dayDetails.distance + " days"
                    : -dayDetails.distance + " days ago",
                "Week " + panel.weekNumber(panel.selected),
                "Day " + panel.dayOfYear(panel.selected) + " of the year"
            ].join(" · ")
            color: Theme.text
            font.family: Theme.fontMono
            font.pixelSize: Theme.fontSizeNormal
        }

        // ---------- Note ----------
        Rectangle {
            width: parent.width
            height: 112
            radius: Theme.corner(18)
            color: Theme.surfaceHi
            border.width: editor.activeFocus ? 2 : 0
            border.color: Theme.accent

            Flickable {
                id: scroller
                anchors {
                    fill: parent
                    margins: 14
                }
                clip: true
                boundsBehavior: Flickable.StopAtBounds
                contentWidth: width
                contentHeight: editor.height

                // Keeps the cursor visible while typing.
                function follow(cursor) {
                    if (cursor.y < contentY)
                        contentY = cursor.y;
                    else if (cursor.y + cursor.height > contentY + height)
                        contentY = cursor.y + cursor.height - height;
                }

                TextEdit {
                    id: editor
                    readonly property string day: panel.dayKey(panel.selected)

                    // Assigned instead of bound, otherwise typing would move the cursor.
                    function load() {
                        text = CalendarNotes.notes[day] ?? "";
                        cursorPosition = length;
                    }

                    width: scroller.width
                    height: Math.max(implicitHeight, scroller.height)
                    readOnly: !CalendarNotes.ready
                    textFormat: TextEdit.PlainText
                    wrapMode: TextEdit.Wrap
                    selectByMouse: true
                    color: Theme.text
                    selectionColor: Theme.accent
                    selectedTextColor: Theme.accentText
                    font.family: Theme.fontMono
                    font.pixelSize: Theme.fontSizeNormal
                    Component.onCompleted: load()
                    onDayChanged: load()
                    onCursorRectangleChanged: scroller.follow(cursorRectangle)
                    onTextChanged: {
                        if (CalendarNotes.ready && text !== (CalendarNotes.notes[day] ?? ""))
                            CalendarNotes.set(day, text);
                    }

                    Connections {
                        target: CalendarNotes
                        function onReadyChanged() { editor.load(); }
                    }

                    Text {
                        visible: editor.length === 0
                        text: CalendarNotes.error || "Add a note…"
                        color: CalendarNotes.error ? Theme.error : Theme.textMuted
                        font: editor.font
                    }
                }
            }
        }
    }
}

// DayNote.qml
// Details and note of one day. The text is saved while typing, see
// CalendarNotes.qml.

import QtQuick
import Quickshell
import qs
import qs.settings.controls
import qs.settings.panels

Rectangle {
    id: card
    property string title       // for the search of the settings
    title: "Notes"
    property date day: new Date()
    readonly property var names: Qt.locale("en_US")
    readonly property string key: Qt.formatDate(day, "yyyy-MM-dd")

    implicitHeight: 180
    radius: Theme.corner(24)
    color: Theme.surface

    function focusEditor() {
        editor.forceActiveFocus();
    }

    // ---------- Dates ----------
    // Always at noon, so daylight saving never moves a date to another day.
    function noon(date) {
        return new Date(date.getFullYear(), date.getMonth(), date.getDate(), 12);
    }

    function dayOfYear(date) {
        return Math.round((noon(date) - new Date(date.getFullYear(), 0, 1, 12)) / 86400000) + 1;
    }

    // ISO 8601: the Thursday of a week decides which year the week belongs to.
    function weekNumber(date) {
        const thursday = new Date(date.getFullYear(), date.getMonth(),
            date.getDate() + 3 - (date.getDay() + 6) % 7, 12);
        return Math.floor((dayOfYear(thursday) - 1) / 7) + 1;
    }

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    readonly property int distance: Math.round((noon(day) - noon(clock.date)) / 86400000)

    // ---------- Day ----------
    SettingsText {
        id: heading
        x: 20
        y: 14
        text: card.names.toString(card.day, "dddd, d MMMM")
        color: Theme.accent
        font.weight: Font.Bold
    }

    SettingsText {
        anchors {
            right: parent.right
            rightMargin: 20
            baseline: heading.baseline
        }
        visible: x > heading.x + heading.width + 12
        text: [
            card.distance === 0 ? "Today" : card.distance === 1 ? "Tomorrow" : card.distance === -1 ? "Yesterday"
                : card.distance > 0 ? "In " + card.distance + " days" : -card.distance + " days ago",
            "Week " + card.weekNumber(card.day)
        ].join(" · ")
        color: Theme.textMuted
        font.pixelSize: Theme.fontSizeSmall
    }

    // ---------- Note ----------
    Rectangle {
        anchors {
            top: heading.bottom
            topMargin: 10
            bottom: parent.bottom
            left: parent.left
            right: parent.right
            margins: 14
        }
        radius: Theme.corner(16)
        color: Theme.surfaceHi
        border.width: editor.activeFocus ? 2 : 0
        border.color: Theme.accent

        Flickable {
            id: scroller
            anchors {
                fill: parent
                margins: 12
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
                readonly property string day: card.key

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

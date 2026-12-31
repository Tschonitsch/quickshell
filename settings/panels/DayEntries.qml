// DayEntries.qml
// Appointments of one day in calcurse and below them the notes to check off,
// which belong to no day, under a heading of their own. The question mark shows what can be typed.

// ---------- Imports ----------
import QtQuick
import Quickshell
import qs
import qs.calendar
import qs.settings.controls
import qs.config
// ---------- Imports ----------

Rectangle {
    // ---------- Properties ----------
    id: card
    property string title       // for the search of the settings
    title: "Notes and appointments"
    property date day: new Date()
    readonly property var names: Qt.locale("en_US")
    readonly property var entries: Calcurse.on(day)
    // The help shows by itself while there is nothing else, until the button was
    // clicked.
    readonly property bool empty: entries.length === 0 && Calcurse.todos.length === 0
    property var helpWanted: null       // true or false once clicked
    readonly property bool help: helpWanted ?? empty

    implicitHeight: 180
    radius: Theme.corner(24)
    color: Theme.surface
    // ---------- Properties ----------

    // ---------- Focus Input ----------
    function focusInput() {
        input.focusInput();
    }
    // ---------- Focus Input ----------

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
    // ---------- Dates ----------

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
            right: helpButton.left
            rightMargin: 12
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

    // Colored only while the help is open. The color of the other buttons under
    // the mouse would look as if it still were.
    Rectangle {
        id: helpButton
        function press() {
            card.helpWanted = !card.help;
        }
        anchors {
            right: parent.right
            rightMargin: 14
            verticalCenter: heading.verticalCenter
        }
        width: 24
        height: 24
        radius: Theme.corner(12)
        color: card.help ? Theme.accent : Theme.surfaceHi

        Behavior on color {
            ColorAnimation { duration: Theme.animMed }
        }

        SettingsText {
            anchors.centerIn: parent
            text: "?"
            color: card.help ? Theme.accentText : Theme.text
            font.pixelSize: Theme.fontSizeSmall
            font.weight: Font.DemiBold
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: helpButton.press()
        }
    }
    // ---------- Day ----------

    // ---------- Appointments and Notes ----------
    Flickable {
        // ---------- Properties ----------
        id: list
        // ---------- Properties ----------
        // ---------- Anchors ----------
        anchors {
            top: heading.bottom
            topMargin: 8
            bottom: input.top
            bottomMargin: 8
            left: parent.left
            leftMargin: 12
            right: parent.right
            rightMargin: 12
        }
        // ---------- Anchors ----------
        // ---------- Properties ----------
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        contentHeight: (guide.visible ? guide : rows).height
        // ---------- Properties ----------

        // ---------- Rows ----------
        Column {
            // ---------- Properties ----------
            id: rows
            visible: !guide.visible
            width: list.width
            // ---------- Properties ----------

            // ---------- Appointment Rows ----------
            Repeater {
                model: card.entries

                EntryRow {
                    required property var modelData
                    width: rows.width
                    label: modelData.time !== "" ? TimeText.fromText(modelData.time)
                        + (modelData.end !== "" ? "–" + TimeText.fromText(modelData.end) : "") : "All day"
                    text: modelData.text
                    repeats: modelData.repeats
                    draft: modelData.repeats || modelData.time === "" ? modelData.text : modelData.time
                        + (modelData.end !== "" ? "-" + modelData.end : "") + " " + modelData.text
                    onEdited: text => Calcurse.edit(modelData.hash, modelData.text, text)
                    onRemoved: Calcurse.remove(modelData.hash)
                }
            }
            // ---------- Appointment Rows ----------

            // ---------- To Do ----------
            // The notes belong to no day, so they get their own heading.
            Item {
                visible: Calcurse.todos.length > 0
                width: rows.width
                height: todoHeading.height + 22

                Rectangle {
                    y: 8
                    x: 8
                    width: parent.width - 16
                    height: 1
                    color: Theme.surfaceHi
                }

                SettingsText {
                    id: todoHeading
                    x: 8
                    anchors.bottom: parent.bottom
                    anchors.bottomMargin: 2
                    text: "To do"
                    color: Theme.accent
                    font.weight: Font.Bold
                }

                SettingsText {
                    anchors {
                        right: parent.right
                        rightMargin: 8
                        baseline: todoHeading.baseline
                    }
                    text: Calcurse.todos.filter(todo => !todo.done).length + " open"
                    color: Theme.textMuted
                    font.pixelSize: Theme.fontSizeSmall
                }
            }
            // ---------- To Do ----------

            // ---------- Todo List ----------
            TodoList {
                width: rows.width
                spacing: 2
            }
            // ---------- Todo List ----------
        }
        // ---------- Rows ----------

        // ---------- Settings Text: Nothing planned ----------
        SettingsText {
            visible: card.empty && !card.help
            x: 10
            y: 6
            text: "Nothing planned"
            color: Theme.textMuted
        }
        // ---------- Settings Text: Nothing planned ----------

        // ---------- Help ----------
        Column {
            id: guide
            visible: card.help
            x: 10
            width: list.width - 20
            topPadding: 2
            spacing: 6

            Repeater {
                model: [
                    ["- Buy milk", "to check off: click its circle when done"],
                    ["9:30 Dentist", "at a time, takes one hour"],
                    ["9:30-10:15 Dentist", "with an end"],
                    ["Holiday", "the whole day"],
                    ["Holiday until 30.12.", "every day up to then, also with a time"]
                ]

                Row {
                    id: example
                    required property var modelData
                    spacing: 12

                    SettingsText {
                        width: 160
                        text: example.modelData[0]
                        color: Theme.accent
                        font.pixelSize: Theme.fontSizeSmall
                    }

                    SettingsText {
                        width: guide.width - 172
                        wrapMode: Text.Wrap
                        text: example.modelData[1]
                        color: Theme.textMuted
                        font.pixelSize: Theme.fontSizeSmall
                    }
                }
            }
        }
        // ---------- Help ----------
    }
    // ---------- Appointments and Notes ----------

    // ---------- New ----------
    EntryInput {
        id: input
        anchors {
            left: parent.left
            right: parent.right
            bottom: parent.bottom
            margins: 14
        }
        placeholder: "Add something, ? shows how"
        onAdded: text => {
            card.helpWanted = null;
            Calcurse.addTyped(card.day, text);
        }
    }
    // ---------- New ----------
}

// QuickPlanner.qml
// Second tab of the quick menu: this week with its weather, the appointments of
// the chosen day, the notes to check off and a button for the dashboard.

// ---------- Imports ----------
import QtQuick
import Quickshell
import qs
import qs.calendar
import qs.settings.controls
import qs.settings.panels
import qs.config
// ---------- Imports ----------

Item {
    // ---------- Properties ----------
    id: planner
    signal dashboardRequested()
    readonly property int gap: 14
    readonly property var names: Qt.locale("en_US")
    // ---------- Properties ----------

    // ---------- Clock ----------
    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }
    // ---------- Clock ----------

    // ---------- Week ----------
    // Always at noon, so daylight saving never moves a date to another day.
    readonly property date today: new Date(clock.date.getFullYear(), clock.date.getMonth(), clock.date.getDate(), 12)
    readonly property var week: {
        const monday = today.getDate() - (today.getDay() + 6) % 7;
        return [0, 1, 2, 3, 4, 5, 6].map(index => new Date(today.getFullYear(), today.getMonth(), monday + index, 12));
    }
    property int chosen: (new Date().getDay() + 6) % 7     // 0 is Monday
    readonly property date day: week[chosen]
    readonly property var entries: Calcurse.on(day)
    property bool help: false            // how to type, opened with the question mark
    // ---------- Week ----------

    // ---------- Weather ----------
    readonly property var weather: WeatherStore.weather

    Component.onCompleted: WeatherStore.refresh(false)

    // Forecast of a day, null if there is none
    function forecast(date) {
        const days = weather?.all;
        const index = days ? days.time.indexOf(Calcurse.key(date)) : -1;
        return index < 0 ? null : {
            code: days.weather_code[index],
            high: Math.round(days.temperature_2m_max[index]) + "°",
            low: Math.round(days.temperature_2m_min[index]) + "°"
        };
    }
    // ---------- Weather ----------

    // ---------- Days ----------
    Rectangle {
        // ---------- Properties ----------
        radius: Theme.corner(20)
        color: Theme.surface
        id: strip
        width: parent.width
        height: 104
        // ---------- Properties ----------

        // ---------- Days ----------
        Row {
            // ---------- Properties ----------
            id: days
            anchors {
                fill: parent
                margins: 6
            }
            // ---------- Properties ----------

            // ---------- Cell ----------
            Repeater {
                // ---------- Properties ----------
                model: 7
                // ---------- Properties ----------

                // ---------- Cell ----------
                Rectangle {
                    // ---------- Properties ----------
                    id: cell
                    required property int index
                    readonly property date date: planner.week[index]
                    readonly property var sky: planner.forecast(date)
                    readonly property bool chosen: planner.chosen === index
                    readonly property bool isToday: date.getTime() === planner.today.getTime()
                    readonly property color ink: isToday ? Theme.accentText : Theme.text
                    width: days.width / 7
                    height: days.height
                    radius: Theme.corner(15)
                    color: "transparent"
                    readonly property bool on: isToday      // more light under the mouse
                    // ---------- Properties ----------

                    // ---------- Frame ----------
                    // Today is filled, the chosen day outlined. A little smaller
                    // than the cell, so the lines have room for their gap.
                    Rectangle {
                        id: frame
                        anchors {
                            fill: parent
                            margins: 2
                        }
                        radius: cell.radius
                        color: cell.isToday ? Theme.accent : "transparent"
                        border.width: cell.chosen && !cell.isToday ? 2 : 0
                        border.color: Theme.accent
                    }
                    // ---------- Frame ----------

                    // ---------- Day Column ----------
                    Column {
                        anchors.centerIn: parent
                        anchors.verticalCenterOffset: -2       // room for the lines
                        spacing: 2

                        SettingsText {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: planner.names.dayName(cell.date.getDay(), Locale.ShortFormat)
                            color: cell.ink
                            font.pixelSize: Theme.fontSizeSmall
                        }

                        SettingsText {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: cell.date.getDate()
                            color: cell.ink
                            font.weight: Font.Bold
                        }

                        SettingsText {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: cell.sky ? WeatherStore.icon(cell.sky.code, true) : " "
                            color: cell.isToday ? Theme.accentText : Theme.accent
                            font.pixelSize: 20
                            font.family: Theme.fontIcon
                        }

                        SettingsText {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: cell.sky?.high ?? "–"
                            color: cell.ink
                            font.pixelSize: Theme.fontSizeSmall
                        }
                    }
                    // ---------- Day Column ----------

                    // ---------- Span Lines ----------
                    SpanLines {
                        anchors.fill: parent
                        date: cell.date
                        monthly: false
                        outline: cell.isToday || cell.chosen ? frame : null
                        base: height - 2
                    }
                    // ---------- Span Lines ----------

                    // ---------- Properties ----------
                    // A dot in the corner for appointments of this day alone
                    readonly property var spanned: Calcurse.spans[Calcurse.key(date)] ?? []
                    // ---------- Properties ----------
                    // ---------- Appointment Dot ----------
                    Rectangle {
                        anchors {
                            top: parent.top
                            right: parent.right
                            margins: 6
                        }
                        visible: Calcurse.on(cell.date).some(entry => !cell.spanned.some(span => span.text === entry.text))
                        width: 5
                        height: 5
                        radius: 2.5
                        color: cell.isToday ? Theme.accentText : Theme.accent
                    }
                    // ---------- Appointment Dot ----------

                    // ---------- Choose Day ----------
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: planner.chosen = cell.index
                    }
                    // ---------- Choose Day ----------
                }
                // ---------- Cell ----------
            }
            // ---------- Cell ----------

            // ---------- Properties ----------
            HoverGlide { inset: 2 }
            // ---------- Properties ----------
        }
        // ---------- Days ----------
    }
    // ---------- Days ----------

    // ---------- Chosen Day and Notes ----------
    Flickable {
        // ---------- Properties ----------
        anchors {
            top: strip.bottom
            topMargin: planner.gap
            bottom: guide.visible ? guide.top : input.top
            bottomMargin: planner.gap
        }
        width: parent.width
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        contentHeight: content.height
        // ---------- Properties ----------

        // ---------- Content ----------
        Column {
            // ---------- Properties ----------
            id: content
            width: parent.width
            spacing: planner.gap
            // ---------- Properties ----------

            // ---------- Day Weather ----------
            Rectangle {
                // ---------- Properties ----------
                radius: Theme.corner(20)
                color: Theme.surface
                width: parent.width
                height: appointments.height + 24
                // ---------- Properties ----------

                // ---------- Appointments ----------
                Column {
                    // ---------- Properties ----------
                    id: appointments
                    x: 12
                    y: 12
                    width: parent.width - 24
                    spacing: 6
                    // ---------- Properties ----------

                    // ---------- Head ----------
                    Item {
                        // ---------- Properties ----------
                        id: head
                        readonly property var sky: planner.forecast(planner.day)
                        readonly property bool now: planner.day.getTime() === planner.today.getTime()
                            && !!planner.weather
                        readonly property int code: now ? planner.weather.current.weather_code : sky?.code ?? 0
                        width: parent.width
                        height: 52
                        // ---------- Properties ----------

                        // ---------- Symbol ----------
                        SettingsText {
                            id: symbol
                            x: 6
                            anchors.verticalCenter: parent.verticalCenter
                            visible: head.sky !== null
                            text: head.sky ? WeatherStore.icon(head.code,
                                !head.now || planner.weather.current.is_day === 1) : ""
                            font.pixelSize: 40
                            font.family: Theme.fontIcon
                            color: Theme.accent
                        }
                        // ---------- Symbol ----------

                        // ---------- Degrees ----------
                        SettingsText {
                            id: degrees
                            anchors {
                                left: symbol.visible ? symbol.right : parent.left
                                leftMargin: symbol.visible ? 12 : 6
                                verticalCenter: parent.verticalCenter
                            }
                            visible: head.sky !== null
                            text: head.now ? Math.round(planner.weather.current.temperature_2m) + "°"
                                : head.sky?.high ?? ""
                            color: Theme.accent
                            font.pixelSize: 30
                            font.weight: Font.Bold
                        }
                        // ---------- Degrees ----------

                        // ---------- Date and Weather ----------
                        Column {
                            anchors {
                                left: degrees.visible ? degrees.right : parent.left
                                leftMargin: degrees.visible ? 14 : 6
                                right: parent.right
                                verticalCenter: parent.verticalCenter
                            }

                            SettingsText {
                                width: parent.width
                                elide: Text.ElideRight
                                text: planner.names.toString(planner.day, "dddd, d MMMM")
                                font.weight: Font.Bold
                            }

                            SettingsText {
                                width: parent.width
                                elide: Text.ElideRight
                                text: head.sky ? WeatherStore.describe(head.code) + " · ↑ " + head.sky.high
                                        + " ↓ " + head.sky.low
                                    : WeatherStore.error || "No weather for this day"
                                color: Theme.textMuted
                                font.pixelSize: Theme.fontSizeSmall
                            }
                        }
                        // ---------- Date and Weather ----------
                    }
                    // ---------- Head ----------

                    // ---------- Weather Hours ----------
                    // The hours of the day, as on the weather page of the dashboard
                    WeatherHours {
                        visible: head.sky !== null
                        width: parent.width
                        every: 2
                        week: planner.weather?.allHours ?? null
                        day: planner.weather?.all.time.indexOf(Calcurse.key(planner.day)) ?? 0
                        today: planner.weather?.all.time.indexOf(WeatherStore.date) ?? 0
                        currentHour: WeatherStore.hour
                    }
                    // ---------- Weather Hours ----------

                    // ---------- Appointment Rows ----------
                    Repeater {
                        model: planner.entries

                        EntryRow {
                            required property var modelData
                            width: appointments.width
                            label: modelData.time !== ""
                                ? TimeText.fromText(modelData.time)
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

                    // ---------- Settings Text: No appointments ----------
                    SettingsText {
                        visible: planner.entries.length === 0
                        x: 10
                        text: "No appointments"
                        color: Theme.textMuted
                    }
                    // ---------- Settings Text: No appointments ----------
                }
                // ---------- Appointments ----------
            }
            // ---------- Day Weather ----------

            // ---------- To Do ----------
            Rectangle {
                radius: Theme.corner(20)
                color: Theme.surface
                width: parent.width
                height: notes.height + 24

                Column {
                    id: notes
                    x: 12
                    y: 12
                    width: parent.width - 24
                    spacing: 2

                    SettingsText {
                        x: 8
                        text: "To do"
                        color: Theme.accent
                        font.weight: Font.Bold
                    }

                    TodoList {
                        width: notes.width
                        spacing: 2
                    }

                    SettingsText {
                        visible: Calcurse.todos.length === 0
                        x: 8
                        text: "Nothing to do"
                        color: Theme.textMuted
                    }
                }
            }
            // ---------- To Do ----------
        }
        // ---------- Content ----------
    }
    // ---------- Chosen Day and Notes ----------

    // ---------- Help ----------
    // The same examples as in the card of the dashboard, see DayEntries.qml
    Rectangle {
        id: guide
        visible: planner.help
        anchors {
            bottom: input.top
            bottomMargin: planner.gap
        }
        width: parent.width
        height: examples.height + 24
        radius: Theme.corner(20)
        color: Theme.surface

        Column {
            id: examples
            x: 20
            y: 12
            width: parent.width - 40
            spacing: 8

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
                        width: 150
                        text: example.modelData[0]
                        color: Theme.accent
                        font.pixelSize: Theme.fontSizeSmall
                    }

                    SettingsText {
                        width: examples.width - 162
                        wrapMode: Text.Wrap
                        text: example.modelData[1]
                        color: Theme.textMuted
                        font.pixelSize: Theme.fontSizeSmall
                    }
                }
            }
        }
    }
    // ---------- Help ----------

    // ---------- New ----------
    // An appointment goes to the chosen day, "- text" becomes a note.
    EntryInput {
        id: input
        anchors {
            bottom: dashboard.top
            bottomMargin: planner.gap
        }
        width: parent.width - helpButton.width - 8
        placeholder: "Add something, ? shows how"
        onAdded: text => {
            planner.help = false;
            Calcurse.addTyped(planner.day, text);
        }
    }

    // Colored only while the help is open.
    Rectangle {
        id: helpButton
        anchors {
            right: parent.right
            verticalCenter: input.verticalCenter
        }
        width: input.height
        height: input.height
        radius: Theme.corner(height / 2)
        readonly property color base: planner.help ? Theme.accent : Theme.surfaceHi
        color: helpMouse.containsMouse ? Theme.hovered(base) : base

        SettingsText {
            anchors.centerIn: parent
            text: "?"
            color: planner.help ? Theme.accentText : Theme.text
            font.weight: Font.DemiBold
        }

        MouseArea {
            id: helpMouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: planner.help = !planner.help
        }
    }
    // ---------- New ----------

    // ---------- Dashboard ----------
    // The large calendar with weather and world clock
    SettingsButton {
        id: dashboard
        anchors.bottom: parent.bottom
        width: parent.width
        height: 40
        text: "\uf0e4  Open dashboard"
        onClicked: planner.dashboardRequested()
    }
    // ---------- Dashboard ----------
}

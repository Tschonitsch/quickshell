// MonthCalendar.qml
// The month at a glance, weeks start on Monday. Days with
// appointments in calcurse have up to three dots. Used by the dashboard page and the quick menu.

import QtQuick
import Quickshell
import qs
import qs.calendar
import qs.quick
import qs.settings.controls
import qs.settings.panels

Rectangle {
    id: card
    property string title       // for the search of the settings
    title: "Calendar"
    property var selected: null             // outlined day
    property bool wheel: false              // the mouse wheel changes the month
    signal dayClicked(date day)
    readonly property int padding: 14
    readonly property int cellHeight: 30
    readonly property var names: Qt.locale("en_US")

    height: content.height + 2 * padding - 4
    radius: Theme.corner(20)
    color: Theme.surface

    // ---------- Month ----------
    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    property int offset: 0      // months from the current one
    // Always at noon, so daylight saving never moves a date to another day.
    readonly property date first: new Date(clock.date.getFullYear(), clock.date.getMonth() + offset, 1, 12)

    function cell(index) {
        return new Date(first.getFullYear(), first.getMonth(), 1 - (first.getDay() + 6) % 7 + index, 12);
    }

    WheelSteps {
        enabled: card.wheel
        onStepped: steps => card.offset -= steps
    }

    Column {
        id: content
        x: card.padding
        y: card.padding - 4
        width: parent.width - 2 * card.padding
        spacing: 6

        // ---------- Name and Navigation ----------
        Item {
            width: parent.width
            height: 32

            SettingsText {
                anchors.verticalCenter: parent.verticalCenter
                text: card.names.standaloneMonthName(card.first.getMonth()) + " " + card.first.getFullYear()
                color: Theme.accent
                font.weight: Font.Bold
            }

            Row {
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
            id: grid
            columns: 7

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

            // ---------- Days ----------
            Repeater {
                model: 42       // six weeks, so the height never changes

                Item {
                    id: day
                    required property int index
                    readonly property date date: card.cell(index)
                    readonly property bool isToday: date.toDateString() === clock.date.toDateString()
                    readonly property bool isSelected: date.toDateString() === card.selected?.toDateString()
                    width: content.width / 7
                    height: card.cellHeight

                    Rectangle {
                        anchors.centerIn: parent
                        width: 36
                        height: parent.height - 2
                        radius: Theme.corner(12)
                        color: day.isToday ? Theme.accent : dayMouse.containsMouse ? Theme.hovered(Theme.surface) : "transparent"
                        border.width: day.isSelected && !day.isToday ? 2 : 0
                        border.color: Theme.accent
                    }

                    SettingsText {
                        anchors.centerIn: parent
                        text: day.date.getDate()
                        color: day.isToday ? Theme.accentText : Theme.text
                        opacity: day.isToday || day.date.getMonth() === card.first.getMonth() ? 1 : 0.35
                        font.pixelSize: Theme.fontSizeSmall
                        font.weight: day.isToday ? Font.Bold : Font.Normal
                    }

                    // Appointments
                    Row {
                        anchors {
                            horizontalCenter: parent.horizontalCenter
                            bottom: parent.bottom
                            bottomMargin: 3
                        }
                        spacing: 2

                        Repeater {
                            model: Math.min(3, Calcurse.on(day.date).length)

                            Rectangle {
                                width: 4
                                height: 4
                                radius: 2
                                color: day.isToday ? Theme.accentText : Theme.accent
                            }
                        }
                    }

                    MouseArea {
                        id: dayMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: card.dayClicked(day.date)
                    }
                }
            }
        }
    }
}

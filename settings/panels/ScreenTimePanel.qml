// ScreenTimePanel.qml
// Screen time of the last seven days (see ScreenTime.qml): today in numbers, a
// bar for each day and every program of the chosen day or of all of them. A
// click on a day picks it, one on a program shows its window.

// ---------- Imports ----------
import QtQuick
import Quickshell
import qs
import qs.bar
import qs.bar.popouts
import qs.launcher
import qs.settings.controls
// ---------- Imports ----------

Column {
    // ---------- Properties ----------
    id: panel
    spacing: 12
    // ---------- Properties ----------

    // ---------- State ----------
    property int chosen: 6              // day in "week", 6 is today
    property bool everything: false     // all seven days together
    readonly property var names: Qt.locale("en_US")

    // Oldest first, days without anything counted have no programs.
    readonly property var week: {
        const now = new Date(ScreenTime.today + "T12:00:00");
        return [6, 5, 4, 3, 2, 1, 0].map(back => {
            const date = new Date(now.getFullYear(), now.getMonth(), now.getDate() - back, 12);
            const programs = ScreenTime.days[ScreenTime.dayKey(date)] ?? {};
            return { date: date, programs: programs,
                seconds: Object.values(programs).reduce((sum, entry) => sum + entry.seconds, 0) };
        });
    }
    readonly property real busiest: Math.max(1, ...week.map(day => day.seconds))
    readonly property real weekTotal: week.reduce((sum, day) => sum + day.seconds, 0)
    readonly property int countedDays: week.filter(day => day.seconds >= 60).length

    // Programs of what is chosen, the longest first
    readonly property var programs: {
        const sums = {};
        for (const day of everything ? week : [week[chosen]]) {
            for (const [id, entry] of Object.entries(day.programs)) {
                sums[id] = { id: id, name: entry.name, seconds: (sums[id]?.seconds ?? 0) + entry.seconds };
            }
        }
        // Under a minute is left out, unless there is nothing longer.
        const all = Object.values(sums).sort((a, b) => b.seconds - a.seconds);
        const longer = all.filter(entry => entry.seconds >= 60);
        return longer.length > 0 ? longer : all.filter(entry => entry.seconds >= 1);
    }
    readonly property real total: programs.reduce((sum, entry) => sum + entry.seconds, 0)

    function dayName(index) {
        return index === 6 ? "Today" : names.toString(week[index].date, "ddd d");
    }

    // Times are written and windows shown like on the dashboard. Also keeps the
    // counting up to date.
    ScreenTimeView {
        id: view
        visible: false
    }
    // ---------- State ----------

    // ---------- Today ----------
    SettingsCard {
        icon: "\udb80\udcf6"
        title: "Today"

        Row {
            width: parent.width

            Repeater {
                model: [
                    { name: "used", value: view.duration(panel.week[6].seconds) },
                    { name: "computer on", value: view.duration(ScreenTime.computerOn) },
                    { name: "actively used", value: ScreenTime.computerOn > 0
                        ? Math.min(100, Math.round(panel.week[6].seconds / ScreenTime.computerOn * 100)) + "%" : "–" },
                    { name: ScreenTime.runningSince ? "uptime, since " + view.moment(ScreenTime.runningSince) : "uptime",
                        value: view.longDuration(ScreenTime.uptime) }
                ]

                Column {
                    required property var modelData
                    required property int index
                    width: parent.width / 4

                    SettingsText {
                        text: parent.modelData.value
                        color: parent.index === 0 ? Theme.accent : Theme.text
                        font.pixelSize: Theme.fontSizeXL
                        font.weight: Font.Bold
                    }

                    SettingsText {
                        width: parent.width - 8
                        elide: Text.ElideRight
                        text: parent.modelData.name
                        color: Theme.textMuted
                        font.pixelSize: Theme.fontSizeSmall
                    }
                }
            }
        }
    }
    // ---------- Today ----------

    // ---------- Days ----------
    SettingsCard {
        // ---------- Properties ----------
        icon: "\udb82\ude33"
        title: "Last 7 days"
        // ---------- Properties ----------

        // ---------- Chart ----------
        Row {
            id: chart
            width: parent.width

            Repeater {
                model: 7

                MouseArea {
                    id: day
                    required property int index
                    readonly property real seconds: panel.week[index].seconds
                    readonly property bool picked: panel.everything || panel.chosen === index
                    width: chart.width / 7
                    height: column.height
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        panel.everything = false;
                        panel.chosen = index;
                    }

                    Column {
                        id: column
                        width: parent.width
                        spacing: 6

                        SettingsText {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: day.seconds > 0 ? view.duration(day.seconds) : "–"
                            color: day.picked ? Theme.text : Theme.textMuted
                            font.pixelSize: Theme.fontSizeSmall
                        }

                        Item {
                            width: parent.width
                            height: 110

                            Rectangle {
                                anchors {
                                    bottom: parent.bottom
                                    horizontalCenter: parent.horizontalCenter
                                }
                                width: Math.min(56, parent.width - 16)
                                height: Math.max(4, parent.height * day.seconds / panel.busiest)
                                radius: Theme.corner(Math.min(8, height / 2))
                                color: day.picked ? Theme.accent : day.containsMouse ? Theme.textMuted : Theme.surfaceHi
                            }
                        }

                        SettingsText {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: panel.dayName(day.index)
                            color: day.picked ? Theme.accent : Theme.textMuted
                            font.pixelSize: Theme.fontSizeSmall
                        }
                    }
                }
            }
        }
        // ---------- Chart ----------

        // ---------- Week Total ----------
        Item {
            width: parent.width
            height: 32

            SettingsText {
                anchors.verticalCenter: parent.verticalCenter
                text: view.duration(panel.weekTotal) + " in total · "
                    + view.duration(panel.countedDays > 0 ? panel.weekTotal / panel.countedDays : 0)
                    + " on average per day"
                color: Theme.textMuted
                font.pixelSize: Theme.fontSizeSmall
            }

            SettingsButton {
                anchors.right: parent.right
                text: "All 7 days"
                selected: panel.everything
                onClicked: panel.everything = !panel.everything
            }
        }
        // ---------- Week Total ----------
    }
    // ---------- Days ----------

    // ---------- Programs ----------
    SettingsCard {
        // ---------- Properties ----------
        icon: "\udb80\udc3b"
        title: "Programs, " + (panel.everything ? "last 7 days"
            : panel.chosen === 6 ? "today" : panel.dayName(panel.chosen))
        // ---------- Properties ----------

        // ---------- Settings Text: Nothing counted ----------
        SettingsText {
            visible: panel.programs.length === 0
            text: "Nothing counted"
            color: Theme.textMuted
        }
        // ---------- Settings Text: Nothing counted ----------

        // ---------- Program Rows ----------
        // A number as model, so the rows stay while the times grow.
        Column {
            // ---------- Properties ----------
            width: parent.width
            // ---------- Properties ----------

            // ---------- Program Row ----------
            Repeater {
                // ---------- Properties ----------
                model: panel.programs.length
                // ---------- Properties ----------

                // ---------- Row Content ----------
                Rectangle {
                    // ---------- Properties ----------
                    id: row
                    required property int index
                    readonly property var entry: panel.programs[index] ?? { id: "", name: "", seconds: 0 }
                    width: parent.width
                    height: 40
                    radius: Theme.corner(12)
                    color: mouse.containsMouse ? Theme.surfaceHi : "transparent"
                    // ---------- Properties ----------

                    // ---------- Icon ----------
                    TintedIcon {
                        id: icon
                        x: 8
                        anchors.verticalCenter: parent.verticalCenter
                        size: 20
                        // Steam installs the icons of its games under this name.
                        source: IconIndex.source(DesktopEntries.heuristicLookup(row.entry.id)?.icon
                            ?? row.entry.id.replace(/^steam_app_/, "steam_icon_"))
                    }
                    // ---------- Icon ----------

                    // ---------- Fallback Icon ----------
                    // Without an icon: a controller for games, otherwise a window
                    SettingsText {
                        anchors.centerIn: icon
                        visible: icon.status !== Image.Ready
                        text: /^steam_app_/.test(row.entry.id) ? "\uf11b" : "\uf2d0"
                        color: Theme.accent
                        font.family: Theme.fontIcon
                        font.pixelSize: 16
                    }
                    // ---------- Fallback Icon ----------

                    // ---------- Program Name ----------
                    SettingsText {
                        anchors {
                            left: icon.right
                            leftMargin: 12
                            right: share.left
                            rightMargin: 12
                            verticalCenter: parent.verticalCenter
                        }
                        elide: Text.ElideRight
                        text: row.entry.name
                        textFormat: Text.PlainText
                    }
                    // ---------- Program Name ----------

                    // ---------- Share ----------
                    // Share of the longest one
                    Rectangle {
                        id: share
                        anchors {
                            right: time.left
                            rightMargin: 16
                            verticalCenter: parent.verticalCenter
                        }
                        width: Math.round(row.width * 0.35)
                        height: 4
                        radius: Theme.corner(2)
                        color: Theme.surfaceHi

                        Rectangle {
                            width: parent.width * row.entry.seconds / Math.max(1, panel.programs[0]?.seconds ?? 1)
                            height: parent.height
                            radius: parent.radius
                            color: Theme.accent
                        }
                    }
                    // ---------- Share ----------

                    // ---------- Time ----------
                    SettingsText {
                        id: time
                        anchors {
                            right: parent.right
                            rightMargin: 8
                            verticalCenter: parent.verticalCenter
                        }
                        width: 130
                        horizontalAlignment: Text.AlignRight
                        text: view.duration(row.entry.seconds) + " · "
                            + Math.round(row.entry.seconds / Math.max(1, panel.total) * 100) + "%"
                    }
                    // ---------- Time ----------

                    // ---------- Mouse ----------
                    MouseArea {
                        id: mouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: view.show(row.entry.id)
                    }
                    // ---------- Mouse ----------
                }
                // ---------- Row Content ----------
            }
            // ---------- Program Row ----------
        }
        // ---------- Program Rows ----------

        // ---------- Privacy Note ----------
        SettingsText {
            width: parent.width
            wrapMode: Text.Wrap
            text: "Only the window in front counts. Kept for seven days, on this computer only."
            color: Theme.textMuted
            font.pixelSize: Theme.fontSizeSmall
        }
        // ---------- Privacy Note ----------
    }
    // ---------- Programs ----------
}

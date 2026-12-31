// NotificationStatsPanel.qml
// Notifications of the last seven days (see NotificationStats.qml): today in
// numbers, a bar for each day, the time of day and every program of the chosen
// day or of all of them. A click on a day picks it.

// ---------- Imports ----------
import QtQuick
import Quickshell
import Quickshell.Widgets
import qs
import qs.notifications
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

    // Oldest first
    readonly property var week: {
        const now = new Date(NotificationStats.todayKey + "T12:00:00");
        return [6, 5, 4, 3, 2, 1, 0].map(back => {
            const date = new Date(now.getFullYear(), now.getMonth(), now.getDate() - back, 12);
            const day = NotificationStats.days[NotificationStats.dayKey(date)];
            const hours = day?.hours ?? new Array(24).fill(0);
            return { date: date, hours: hours, apps: day?.apps ?? {},
                count: hours.reduce((sum, count) => sum + count, 0) };
        });
    }
    readonly property int busiest: Math.max(1, ...week.map(day => day.count))
    readonly property int weekTotal: week.reduce((sum, day) => sum + day.count, 0)
    readonly property int countedDays: week.filter(day => day.count > 0).length
    readonly property var picked: everything ? week : [week[chosen]]
    readonly property int total: picked.reduce((sum, day) => sum + day.count, 0)

    // Programs of what is chosen, the most first
    readonly property var apps: {
        const sums = {};
        for (const day of picked) {
            for (const [name, entry] of Object.entries(day.apps))
                sums[name] = { count: (sums[name]?.count ?? 0) + entry.count, icon: entry.icon };
        }
        return NotificationStats.sorted(sums);
    }

    // Two hours per bar
    readonly property var daytime: Array.from({ length: 12 }, (_, index) =>
        picked.reduce((sum, day) => sum + day.hours[2 * index] + day.hours[2 * index + 1], 0))

    readonly property string chosenName: everything ? "last 7 days"
        : chosen === 6 ? "today" : dayName(chosen)

    function dayName(index) {
        return index === 6 ? "Today" : names.toString(week[index].date, "ddd d");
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
                    { name: "notifications", value: NotificationStats.total },
                    { name: "programs", value: NotificationStats.apps.length },
                    { name: "most from", value: NotificationStats.apps[0]?.name ?? "–" },
                    { name: "last 7 days", value: panel.weekTotal }
                ]

                Column {
                    required property var modelData
                    required property int index
                    width: parent.width / 4

                    SettingsText {
                        width: parent.width - 8
                        elide: Text.ElideRight
                        text: parent.modelData.value
                        color: parent.index === 0 ? Theme.accent : Theme.text
                        font.pixelSize: Theme.fontSizeXL
                        font.weight: Font.Bold
                    }

                    SettingsText {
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
                    readonly property int count: panel.week[index].count
                    readonly property bool lit: panel.everything || panel.chosen === index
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
                            text: day.count > 0 ? day.count : "–"
                            color: day.lit ? Theme.text : Theme.textMuted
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
                                height: Math.max(4, parent.height * day.count / panel.busiest)
                                radius: Theme.corner(Math.min(8, height / 2))
                                color: day.lit ? Theme.accent
                                    : day.containsMouse ? Theme.textMuted : Theme.surfaceHi
                            }
                        }

                        SettingsText {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: panel.dayName(day.index)
                            color: day.lit ? Theme.accent : Theme.textMuted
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
                text: panel.weekTotal + " in total · "
                    + Math.round(panel.weekTotal / Math.max(1, panel.countedDays))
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

    // ---------- Time of Day ----------
    SettingsCard {
        icon: "\udb80\udd50"
        title: "Over the day, " + panel.chosenName

        Row {
            id: hours
            readonly property int most: Math.max(1, ...panel.daytime)
            width: parent.width
            spacing: 6

            Repeater {
                model: 12

                Column {
                    id: slot
                    required property int index
                    readonly property int count: panel.daytime[index]
                    width: (hours.width - 11 * hours.spacing) / 12
                    spacing: 6

                    Item {
                        width: parent.width
                        height: 70

                        Rectangle {
                            anchors.bottom: parent.bottom
                            width: parent.width
                            height: 4 + (parent.height - 4) * slot.count / hours.most
                            radius: Theme.corner(4)
                            color: slot.count > 0 ? Theme.accent : Theme.surfaceHi
                        }
                    }

                    SettingsText {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: 2 * slot.index
                        color: Theme.textMuted
                        font.pixelSize: Theme.fontSizeSmall
                    }
                }
            }
        }
    }
    // ---------- Time of Day ----------

    // ---------- Programs ----------
    SettingsCard {
        // ---------- Properties ----------
        icon: "\udb80\udc3b"
        title: "Programs, " + panel.chosenName
        // ---------- Properties ----------

        // ---------- Settings Text: Nothing counted ----------
        SettingsText {
            visible: panel.apps.length === 0
            text: "Nothing counted"
            color: Theme.textMuted
        }
        // ---------- Settings Text: Nothing counted ----------

        // ---------- App Rows ----------
        Column {
            // ---------- Properties ----------
            width: parent.width
            // ---------- Properties ----------

            // ---------- App Row ----------
            Repeater {
                // ---------- Properties ----------
                model: panel.apps.length
                // ---------- Properties ----------

                // ---------- Row Content ----------
                Item {
                    // ---------- Properties ----------
                    id: row
                    required property int index
                    readonly property var entry: panel.apps[index] ?? { name: "", icon: "", count: 0 }
                    width: parent.width
                    height: 40
                    // ---------- Properties ----------

                    // ---------- Icon ----------
                    IconImage {
                        id: icon
                        x: 8
                        anchors.verticalCenter: parent.verticalCenter
                        width: 20
                        height: 20
                        source: row.entry.icon
                    }
                    // ---------- Icon ----------

                    // ---------- Fallback Icon ----------
                    // Without an icon: bell
                    SettingsText {
                        anchors.centerIn: icon
                        visible: icon.status !== Image.Ready
                        text: "\uf0f3"
                        color: Theme.accent
                        font.family: Theme.fontIcon
                        font.pixelSize: 16
                    }
                    // ---------- Fallback Icon ----------

                    // ---------- App Name ----------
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
                    }
                    // ---------- App Name ----------

                    // ---------- Share ----------
                    // Share of the one with the most
                    Rectangle {
                        id: share
                        anchors {
                            right: number.left
                            rightMargin: 16
                            verticalCenter: parent.verticalCenter
                        }
                        width: Math.round(row.width * 0.35)
                        height: 4
                        radius: Theme.corner(2)
                        color: Theme.surfaceHi

                        Rectangle {
                            width: parent.width * row.entry.count / Math.max(1, panel.apps[0]?.count ?? 1)
                            height: parent.height
                            radius: parent.radius
                            color: Theme.accent
                        }
                    }
                    // ---------- Share ----------

                    // ---------- Number ----------
                    SettingsText {
                        id: number
                        anchors {
                            right: parent.right
                            rightMargin: 8
                            verticalCenter: parent.verticalCenter
                        }
                        width: 130
                        horizontalAlignment: Text.AlignRight
                        text: row.entry.count + " · "
                            + Math.round(row.entry.count / Math.max(1, panel.total) * 100) + "%"
                    }
                    // ---------- Number ----------
                }
                // ---------- Row Content ----------
            }
            // ---------- App Row ----------
        }
        // ---------- App Rows ----------

        // ---------- Privacy Note ----------
        SettingsText {
            width: parent.width
            wrapMode: Text.Wrap
            text: "Only the number per program and hour is kept, for seven days, on this computer only."
            color: Theme.textMuted
            font.pixelSize: Theme.fontSizeSmall
        }
        // ---------- Privacy Note ----------
    }
    // ---------- Programs ----------
}

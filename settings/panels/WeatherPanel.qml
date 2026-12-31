// WeatherPanel.qml
// Weather of one place: now, every hour of the chosen day and the seven days to
// choose from.

// ---------- Imports ----------
import QtQuick
import Quickshell
import qs
import qs.settings.controls
import qs.settings.panels
import qs.config
// ---------- Imports ----------

Column {
    // ---------- Properties ----------
    id: panel
    property string title       // for the search of the settings
    title: "Weather"
    spacing: 12

    readonly property var weather: WeatherStore.weather
    readonly property var names: Qt.locale("en_US")
    property bool choosing: false
    property int day: 0                     // 0 is today
    // ---------- Properties ----------

    // ---------- Formatting ----------
    function degrees(value) {
        return Math.round(value) + "°";
    }

    function dateOf(index) {
        const parts = weather.daily.time[index].split("-").map(Number);
        return new Date(parts[0], parts[1] - 1, parts[2], 12);
    }

    function closeSearch() {
        choosing = false;
        WeatherStore.clearSearch();
    }

    // Checks every minute, but only loads when the data is too old.
    Timer {
        interval: 60 * 1000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: WeatherStore.refresh(false)
    }
    // ---------- Formatting ----------

    // ---------- Now and Hours ----------
    Rectangle {
        // ---------- Properties ----------
        width: parent.width
        height: nowContent.height + 28
        radius: Theme.corner(24)
        color: Theme.surface
        // ---------- Properties ----------

        // ---------- Now Content ----------
        Column {
            // ---------- Properties ----------
            id: nowContent
            x: 16
            y: 14
            width: parent.width - 32
            spacing: 10
            // ---------- Properties ----------

            // ---------- Current Weather ----------
            Item {
                // ---------- Properties ----------
                width: parent.width
                height: 48
                // ---------- Properties ----------

                // ---------- Now Icon ----------
                SettingsText {
                    id: nowIcon
                    anchors.verticalCenter: parent.verticalCenter
                    text: panel.weather
                        ? WeatherStore.icon(panel.weather.current.weather_code, panel.weather.current.is_day === 1)
                        : "\udb81\udd90"
                    color: Theme.accent
                    font.family: Theme.fontIcon
                    font.pixelSize: 44
                }
                // ---------- Now Icon ----------

                // ---------- Now Degrees ----------
                SettingsText {
                    id: nowDegrees
                    anchors {
                        left: nowIcon.right
                        leftMargin: 12
                        verticalCenter: parent.verticalCenter
                    }
                    text: panel.weather ? panel.degrees(panel.weather.current.temperature_2m) : "–"
                    font.pixelSize: 36
                    font.weight: Font.Bold
                }
                // ---------- Now Degrees ----------

                // ---------- Description and Temperature ----------
                Column {
                    anchors {
                        left: nowDegrees.right
                        leftMargin: 14
                        right: placeButtons.left
                        rightMargin: 10
                        verticalCenter: parent.verticalCenter
                    }
                    spacing: 3

                    SettingsText {
                        width: parent.width
                        elide: Text.ElideRight
                        text: [panel.weather ? WeatherStore.describe(panel.weather.current.weather_code) : "",
                            WeatherStore.place?.name ?? (WeatherStore.loading ? "Loading…" : "No place")]
                            .filter(part => part !== "").join(" · ")
                        font.weight: Font.DemiBold
                    }

                    SettingsText {
                        width: parent.width
                        elide: Text.ElideRight
                        text: panel.weather ? "Feels " + panel.degrees(panel.weather.current.apparent_temperature)
                            + " · Humidity " + panel.weather.current.relative_humidity_2m + "%"
                            + " · \uef16 " + Math.round(panel.weather.current.wind_speed_10m) + " km/h" : ""
                        color: Theme.textMuted
                        font.pixelSize: Theme.fontSizeSmall
                    }
                }
                // ---------- Description and Temperature ----------

                // ---------- Place Buttons ----------
                Row {
                    id: placeButtons
                    anchors {
                        right: parent.right
                        verticalCenter: parent.verticalCenter
                    }
                    spacing: 6

                    SettingsButton {
                        text: "\uf021"
                        enabled: !WeatherStore.loading
                        onClicked: WeatherStore.refresh(true)
                    }

                    SettingsButton {
                        icon: "\udb81\udfd9"
                        text: panel.choosing ? "Cancel" : "Change place"
                        onClicked: {
                            if (panel.choosing) {
                                panel.closeSearch();
                            } else {
                                panel.choosing = true;
                                searchField.text = "";
                                searchField.forceActiveFocus();
                            }
                        }
                    }
                }
                // ---------- Place Buttons ----------
            }
            // ---------- Current Weather ----------

            // ---------- Place Search ----------
            Column {
                // ---------- Properties ----------
                visible: panel.choosing
                width: parent.width
                spacing: 8
                // ---------- Properties ----------

                // ---------- Search Field ----------
                Rectangle {
                    width: parent.width
                    height: 40
                    radius: Theme.corner(20)
                    color: Theme.surfaceHi

                    TextInput {
                        id: searchField
                        anchors {
                            fill: parent
                            leftMargin: 18
                            rightMargin: 18
                        }
                        verticalAlignment: TextInput.AlignVCenter
                        clip: true
                        selectByMouse: true
                        color: Theme.text
                        selectionColor: Theme.accent
                        selectedTextColor: Theme.accentText
                        font.family: Theme.fontMono
                        font.pixelSize: Theme.fontSizeNormal
                        onAccepted: WeatherStore.search(text)

                        SettingsText {
                            anchors.verticalCenter: parent.verticalCenter
                            visible: searchField.text === ""
                            text: "City, then Enter"
                            color: Theme.textMuted
                        }
                    }
                }
                // ---------- Search Field ----------

                // ---------- Search Error ----------
                SettingsText {
                    visible: text !== ""
                    text: WeatherStore.searchError
                    color: Theme.textMuted
                }
                // ---------- Search Error ----------

                // ---------- Matches ----------
                Flow {
                    width: parent.width
                    spacing: 6

                    Repeater {
                        model: WeatherStore.matches

                        SettingsButton {
                            required property var modelData
                            text: [modelData.name, modelData.admin1, modelData.country]
                                .filter((part, index, all) => part && all.indexOf(part) === index).join(", ")
                            onClicked: {
                                WeatherStore.choose(modelData);
                                panel.closeSearch();
                            }
                        }
                    }

                    SettingsButton {
                        icon: "\udb82\ude60"
                        text: "Use my IP address"
                        selected: WeatherStore.automatic
                        onClicked: {
                            WeatherStore.useAutomatic();
                            panel.closeSearch();
                        }
                    }
                }
                // ---------- Matches ----------
            }
            // ---------- Place Search ----------

            // ---------- Error ----------
            SettingsText {
                visible: text !== ""
                width: parent.width
                wrapMode: Text.Wrap
                text: WeatherStore.error
                color: Theme.error
            }
            // ---------- Error ----------

            // ---------- Chosen Day ----------
            Item {
                visible: panel.weather !== null
                width: parent.width
                height: 18

                SettingsText {
                    text: !panel.weather ? "" : panel.day === 0 ? "Today"
                        : panel.names.toString(panel.dateOf(panel.day), "dddd, d MMMM")
                    color: Theme.accent
                    font.weight: Font.Bold
                }

                SettingsText {
                    anchors.right: parent.right
                    text: panel.weather ? "Sun " + TimeText.fromText(panel.weather.daily.sunrise[panel.day].slice(11))
                        + " – " + TimeText.fromText(panel.weather.daily.sunset[panel.day].slice(11)) : ""
                    color: Theme.textMuted
                    font.pixelSize: Theme.fontSizeSmall
                }
            }

            WeatherHours {
                visible: panel.weather !== null
                width: parent.width
                week: panel.weather?.week ?? null
                day: panel.day
                today: panel.weather?.daily.time.indexOf(WeatherStore.date) ?? 0
                currentHour: WeatherStore.hour
            }
            // ---------- Chosen Day ----------
        }
        // ---------- Now Content ----------
    }
    // ---------- Now and Hours ----------

    // ---------- Seven Days ----------
    Rectangle {
        // ---------- Properties ----------
        id: days
        visible: panel.weather !== null
        width: parent.width
        height: dayList.height + 20
        radius: Theme.corner(24)
        color: Theme.surface

        // Range of the bars
        readonly property real coldest: panel.weather ? Math.min(...panel.weather.daily.temperature_2m_min) : 0
        readonly property real warmest: panel.weather ? Math.max(...panel.weather.daily.temperature_2m_max) : 1
        // ---------- Properties ----------

        // ---------- Day List ----------
        Column {
            // ---------- Properties ----------
            id: dayList
            x: 10
            y: 10
            width: parent.width - 20
            // ---------- Properties ----------

            // ---------- Day Rows ----------
            Repeater {
                // ---------- Properties ----------
                model: panel.weather ? panel.weather.daily.time.length : 0
                // ---------- Properties ----------

                // ---------- Day Row ----------
                Rectangle {
                    // ---------- Properties ----------
                    id: row
                    required property int index
                    readonly property var daily: panel.weather.daily
                    readonly property bool chosen: index === panel.day
                    readonly property color ink: chosen ? Theme.accentText : Theme.text
                    readonly property real low: daily.temperature_2m_min[index]
                    readonly property real high: daily.temperature_2m_max[index]
                    width: dayList.width
                    height: 30
                    radius: Theme.corner(14)
                    color: chosen ? Theme.accent : dayMouse.containsMouse ? Theme.hovered(Theme.surface) : "transparent"
                    // ---------- Properties ----------

                    // ---------- Day Name ----------
                    SettingsText {
                        x: 12
                        anchors.verticalCenter: parent.verticalCenter
                        text: row.index === 0 ? "Today" : panel.names.dayName(panel.dateOf(row.index).getDay())
                        color: row.ink
                        font.weight: Font.DemiBold
                    }
                    // ---------- Day Name ----------

                    // ---------- Day Icon ----------
                    SettingsText {
                        x: 112
                        anchors.verticalCenter: parent.verticalCenter
                        text: WeatherStore.icon(row.daily.weather_code[row.index], true)
                        color: row.chosen ? row.ink : Theme.accent
                        font.family: Theme.fontIcon
                        font.pixelSize: 20
                    }
                    // ---------- Day Icon ----------

                    // ---------- Rain Chance ----------
                    SettingsText {
                        x: 144
                        anchors.verticalCenter: parent.verticalCenter
                        text: "\uf043 " + (row.daily.precipitation_probability_max[row.index] ?? 0) + "%"
                        color: row.chosen ? row.ink : Theme.textMuted
                        font.pixelSize: Theme.fontSizeSmall
                    }
                    // ---------- Rain Chance ----------

                    // ---------- Temperatures ----------
                    SettingsText {
                        anchors {
                            right: track.left
                            rightMargin: 10
                            verticalCenter: parent.verticalCenter
                        }
                        text: panel.degrees(row.low)
                        color: row.chosen ? row.ink : Theme.textMuted
                    }

                    Rectangle {
                        id: track
                        x: 246
                        width: parent.width - x - 54
                        height: 6
                        anchors.verticalCenter: parent.verticalCenter
                        radius: Theme.corner(3)
                        color: row.chosen ? Qt.alpha(row.ink, 0.2) : Theme.surfaceHi

                        Rectangle {
                            readonly property real perDegree: parent.width / Math.max(1, days.warmest - days.coldest)
                            x: (row.low - days.coldest) * perDegree
                            width: Math.max(height, (row.high - row.low) * perDegree)
                            height: parent.height
                            radius: parent.radius
                            color: row.chosen ? row.ink : Theme.accent
                        }
                    }

                    SettingsText {
                        anchors {
                            right: parent.right
                            rightMargin: 12
                            verticalCenter: parent.verticalCenter
                        }
                        text: panel.degrees(row.high)
                        color: row.ink
                        font.weight: Font.DemiBold
                    }

                    MouseArea {
                        id: dayMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: panel.day = row.index
                    }
                    // ---------- Temperatures ----------
                }
                // ---------- Day Row ----------
            }
            // ---------- Day Rows ----------

            // ---------- Source ----------
            SettingsText {
                leftPadding: 12
                topPadding: 6
                text: "Open-Meteo.com · updated " + TimeText.time(WeatherStore.updated)
                    + (WeatherStore.automatic ? " · place from your IP address" : "")
                color: Theme.textMuted
                font.pixelSize: 10
            }
            // ---------- Source ----------
        }
        // ---------- Day List ----------
    }
    // ---------- Seven Days ----------
}

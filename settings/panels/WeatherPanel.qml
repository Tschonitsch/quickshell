// WeatherPanel.qml
// Current weather, the next 24 hours and seven days for one place.

import QtQuick
import Quickshell
import qs
import qs.settings.controls
import qs.settings.panels

Column {
    id: panel
    spacing: 12

    readonly property var weather: WeatherStore.weather
    readonly property var names: Qt.locale("en_US")
    property bool choosing: false

    function degrees(value) {
        return Math.round(value) + "°";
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

    // ---------- Now ----------
    Rectangle {
        width: parent.width
        height: nowContent.height + 36
        radius: Theme.corner(24)
        color: Theme.surface

        Column {
            id: nowContent
            x: 20
            y: 16
            width: parent.width - 40
            spacing: 14

            // ---------- Place ----------
            Item {
                width: parent.width
                height: 32

                Row {
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 10

                    SettingsText {
                        text: "\uf041"
                        color: Theme.accent
                        font.pixelSize: Theme.fontSizeXL
                    }

                    SettingsText {
                        id: placeName
                        text: WeatherStore.place?.name ?? (WeatherStore.loading ? "Loading…" : "No place")
                        color: Theme.accent
                        font.pixelSize: Theme.fontSizeXL
                        font.weight: Font.Bold
                    }

                    SettingsText {
                        anchors.baseline: placeName.baseline
                        visible: WeatherStore.automatic && WeatherStore.place !== null
                        text: "from your IP address"
                        color: Theme.textMuted
                        font.pixelSize: Theme.fontSizeSmall
                    }
                }

                Row {
                    anchors.right: parent.right
                    spacing: 6

                    SettingsButton {
                        text: "Refresh"
                        enabled: !WeatherStore.loading
                        onClicked: WeatherStore.refresh(true)
                    }

                    SettingsButton {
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
            }

            // ---------- Place Search ----------
            Column {
                visible: panel.choosing
                width: parent.width
                spacing: 8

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

                SettingsText {
                    visible: text !== ""
                    text: WeatherStore.searchError
                    color: Theme.textMuted
                }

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
                        text: "Use my IP address"
                        selected: WeatherStore.automatic
                        onClicked: {
                            WeatherStore.useAutomatic();
                            panel.closeSearch();
                        }
                    }
                }
            }

            // ---------- Error ----------
            SettingsText {
                visible: text !== ""
                width: parent.width
                wrapMode: Text.Wrap
                text: WeatherStore.error
                color: Theme.error
            }

            // ---------- Current Weather ----------
            Item {
                visible: panel.weather !== null
                width: parent.width
                height: 96

                Row {
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 20

                    SettingsText {
                        anchors.verticalCenter: parent.verticalCenter
                        text: panel.weather
                            ? WeatherStore.icon(panel.weather.current.weather_code, panel.weather.current.is_day === 1) : ""
                        color: Theme.accent
                        font.family: Theme.fontIcon
                        font.pixelSize: 84
                    }

                    SettingsText {
                        anchors.verticalCenter: parent.verticalCenter
                        text: panel.weather ? panel.degrees(panel.weather.current.temperature_2m) + "C" : ""
                        font.pixelSize: 52
                        font.weight: Font.Bold
                    }

                    Column {
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 4

                        SettingsText {
                            text: panel.weather ? WeatherStore.describe(panel.weather.current.weather_code) : ""
                            font.pixelSize: Theme.fontSizeLarge
                            font.weight: Font.DemiBold
                        }

                        SettingsText {
                            text: panel.weather
                                ? "Feels like " + panel.degrees(panel.weather.current.apparent_temperature) : ""
                            color: Theme.textMuted
                        }
                    }
                }

                Grid {
                    anchors {
                        right: parent.right
                        verticalCenter: parent.verticalCenter
                    }
                    visible: parent.width > 640
                    columns: 2
                    columnSpacing: 18
                    rowSpacing: 5

                    Repeater {
                        model: panel.weather ? [
                            "Humidity", panel.weather.current.relative_humidity_2m + " %",
                            "Wind", Math.round(panel.weather.current.wind_speed_10m) + " km/h",
                            "Sunrise", panel.weather.daily.sunrise[0].slice(11),
                            "Sunset", panel.weather.daily.sunset[0].slice(11)
                        ] : []

                        SettingsText {
                            required property var modelData
                            required property int index
                            text: modelData
                            color: index % 2 === 0 ? Theme.textMuted : Theme.text
                        }
                    }
                }
            }
        }
    }

    // ---------- Next 24 Hours ----------
    SettingsCard {
        visible: panel.weather !== null
        title: "Next 24 hours"

        Row {
            id: hours
            readonly property int count: 12
            width: parent.width

            Repeater {
                model: panel.weather ? hours.count : 0

                Column {
                    id: hour
                    required property int index
                    readonly property int at: index * 2     // every second hour
                    readonly property var hourly: panel.weather.hourly
                    width: hours.width / hours.count
                    spacing: 5

                    SettingsText {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: hour.index === 0 ? "Now" : hour.hourly.time[hour.at].slice(11)
                        color: Theme.textMuted
                        font.pixelSize: Theme.fontSizeSmall
                    }

                    SettingsText {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: WeatherStore.icon(hour.hourly.weather_code[hour.at], hour.hourly.is_day[hour.at] === 1)
                        color: Theme.accent
                        font.family: Theme.fontIcon
                        font.pixelSize: 26
                    }

                    SettingsText {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: panel.degrees(hour.hourly.temperature_2m[hour.at])
                        font.weight: Font.DemiBold
                    }

                    SettingsText {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: (hour.hourly.precipitation_probability[hour.at] ?? 0) + "%"
                        color: Theme.textMuted
                        font.pixelSize: Theme.fontSizeSmall
                    }
                }
            }
        }
    }

    // ---------- Seven Days ----------
    SettingsCard {
        visible: panel.weather !== null
        title: "Next days"

        Repeater {
            model: panel.weather ? panel.weather.daily.time.length : 0

            Item {
                id: day
                required property int index
                readonly property var daily: panel.weather.daily
                readonly property date date: {
                    const parts = daily.time[index].split("-").map(Number);
                    return new Date(parts[0], parts[1] - 1, parts[2], 12);
                }
                width: parent.width
                height: 26

                SettingsText {
                    anchors.verticalCenter: parent.verticalCenter
                    text: day.index === 0 ? "Today" : panel.names.dayName(day.date.getDay())
                    font.weight: Font.DemiBold
                }

                SettingsText {
                    x: 120
                    anchors.verticalCenter: parent.verticalCenter
                    text: WeatherStore.icon(day.daily.weather_code[day.index], true)
                    color: Theme.accent
                    font.family: Theme.fontIcon
                    font.pixelSize: 22
                }

                SettingsText {
                    x: 160
                    anchors.verticalCenter: parent.verticalCenter
                    text: WeatherStore.describe(day.daily.weather_code[day.index])
                    color: Theme.textDim
                }

                SettingsText {
                    anchors {
                        right: parent.right
                        rightMargin: 120
                        verticalCenter: parent.verticalCenter
                    }
                    text: "\uf043 " + (day.daily.precipitation_probability_max[day.index] ?? 0) + "%"
                    color: Theme.textMuted
                }

                SettingsText {
                    anchors {
                        right: parent.right
                        verticalCenter: parent.verticalCenter
                    }
                    text: panel.degrees(day.daily.temperature_2m_min[day.index]) + " / "
                        + panel.degrees(day.daily.temperature_2m_max[day.index])
                    font.weight: Font.DemiBold
                }
            }
        }
    }

    // ---------- Source ----------
    SettingsText {
        visible: panel.weather !== null
        leftPadding: 20
        text: "Weather data by Open-Meteo.com · updated " + Qt.formatDateTime(WeatherStore.updated, "HH:mm")
        color: Theme.textMuted
        font.pixelSize: Theme.fontSizeSmall
    }
}

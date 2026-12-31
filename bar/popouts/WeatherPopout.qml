// WeatherPopout.qml
// Weather now, chance of rain and wind, the next hours and five days. The data
// comes from WeatherStore, which the dashboard and the settings use as well.

// ---------- Imports ----------
import QtQuick
import qs
import qs.bar.popouts
import qs.settings.controls
import qs.settings.panels
import qs.config
// ---------- Imports ----------

Column {
    // ---------- Properties ----------
    id: page
    signal settingsRequested()
    width: 400
    spacing: 10

    readonly property var weather: WeatherStore.weather
    readonly property var names: Qt.locale("en_US")
    readonly property int hourCount: 8
    readonly property int dayCount: Math.min(5, weather?.daily.time.length ?? 0)
    // ---------- Properties ----------

    // ---------- On Completed ----------
    Component.onCompleted: WeatherStore.refresh(false)
    // ---------- On Completed ----------

    // ---------- Degrees ----------
    function degrees(value) {
        return Math.round(value) + "°";
    }
    // ---------- Degrees ----------

    // ---------- Properties ----------
    // Hour with the highest chance of rain in the next 24 hours
    readonly property int peak: {
        const chances = weather?.hourly.precipitation_probability ?? [];
        return chances.reduce((best, chance, index) => (chance ?? 0) > (chances[best] ?? 0) ? index : best, 0);
    }

    // Lowest and highest temperature of the shown days, for the bars
    readonly property real coldest: weather ? Math.min(...weather.daily.temperature_2m_min.slice(0, dayCount)) : 0
    readonly property real warmest: weather ? Math.max(...weather.daily.temperature_2m_max.slice(0, dayCount)) : 1
    // ---------- Properties ----------

    // ---------- Label ----------
    component Label: SettingsText {
        color: Theme.textMuted
        font.pixelSize: Theme.fontSizeSmall
    }
    // ---------- Label ----------

    // ---------- Glyph ----------
    component Glyph: SettingsText {
        color: Theme.accent
        font.family: Theme.fontIcon
    }
    // ---------- Glyph ----------

    // ---------- Without Data ----------
    Label {
        visible: page.weather === null
        width: parent.width
        wrapMode: Text.Wrap
        text: WeatherStore.error || "Loading the weather …"
    }
    // ---------- Without Data ----------

    // ---------- Now ----------
    DashboardCard {
        // ---------- Properties ----------
        visible: page.weather !== null
        width: parent.width
        height: 142
        // ---------- Properties ----------
        // ---------- On Clicked ----------
        onClicked: page.settingsRequested()
        // ---------- On Clicked ----------

        // ---------- Place ----------
        Label {
            id: place
            width: parent.width - 100
            elide: Text.ElideRight
            text: (WeatherStore.place?.name ?? "") + " · " + TimeText.time(WeatherStore.updated)
        }
        // ---------- Place ----------

        // ---------- Temperature ----------
        SettingsText {
            id: temperature
            anchors {
                top: place.bottom
                topMargin: 4
            }
            text: page.weather ? page.degrees(page.weather.current.temperature_2m) : ""
            font.pixelSize: 46
            font.weight: Font.Bold
        }
        // ---------- Temperature ----------

        // ---------- Weather Description ----------
        SettingsText {
            anchors {
                left: temperature.right
                leftMargin: 14
                right: symbol.left
                rightMargin: 8
                verticalCenter: temperature.verticalCenter
            }
            text: page.weather ? WeatherStore.describe(page.weather.current.weather_code) : ""
            wrapMode: Text.Wrap
            maximumLineCount: 2
            elide: Text.ElideRight
            font.weight: Font.DemiBold
        }
        // ---------- Weather Description ----------

        // ---------- Symbol ----------
        Glyph {
            id: symbol
            anchors {
                right: parent.right
                verticalCenter: temperature.verticalCenter
            }
            text: page.weather
                ? WeatherStore.icon(page.weather.current.weather_code, page.weather.current.is_day === 1) : ""
            font.pixelSize: 64
        }
        // ---------- Symbol ----------

        // ---------- Feels Like ----------
        Label {
            anchors.bottom: parent.bottom
            text: page.weather ? "Feels like " + page.degrees(page.weather.current.apparent_temperature)
                + " · Humidity " + page.weather.current.relative_humidity_2m + "%" : ""
        }
        // ---------- Feels Like ----------

        // ---------- High and Low ----------
        Label {
            anchors {
                right: parent.right
                bottom: parent.bottom
            }
            text: page.weather ? "↑ " + page.degrees(page.weather.daily.temperature_2m_max[0])
                + "  ↓ " + page.degrees(page.weather.daily.temperature_2m_min[0]) : ""
        }
        // ---------- High and Low ----------
    }
    // ---------- Now ----------

    // ---------- Rain, Wind and Sun ----------
    Row {
        // ---------- Properties ----------
        visible: page.weather !== null
        width: parent.width
        spacing: 10
        // ---------- Properties ----------

        // ---------- Rain, Wind and Sun Values ----------
        Repeater {
            model: page.weather ? [
                {
                    icon: "\uf043",
                    label: "Rain",
                    value: (page.weather.hourly.precipitation_probability[page.peak] ?? 0) + "%",
                    note: (page.weather.hourly.precipitation_probability[page.peak] ?? 0) > 0
                        ? "at " + TimeText.fromText(page.weather.hourly.time[page.peak].slice(11)) : "next 24 hours"
                },
                {
                    icon: "\udb81\udd9d",
                    label: "Wind",
                    value: String(Math.round(page.weather.current.wind_speed_10m)),
                    note: "km/h"
                },
                {
                    icon: "\uf185",
                    label: "Sun",
                    value: TimeText.fromText(page.weather.daily.sunset[0].slice(11)),
                    note: "up " + TimeText.fromText(page.weather.daily.sunrise[0].slice(11))
                }
            ] : []

            Rectangle {
                id: tile
                required property var modelData
                width: (page.width - 20) / 3
                height: 78
                radius: Theme.corner(20)
                color: Theme.surface

                Column {
                    x: 14
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 1

                    Row {
                        spacing: 6

                        Glyph {
                            anchors.verticalCenter: parent.verticalCenter
                            text: tile.modelData.icon
                            font.pixelSize: Theme.fontSizeSmall
                        }

                        Label { text: tile.modelData.label }
                    }

                    SettingsText {
                        text: tile.modelData.value
                        font.pixelSize: Theme.fontSizeXL
                        font.weight: Font.Bold
                    }

                    Label { text: tile.modelData.note }
                }
            }
        }
        // ---------- Rain, Wind and Sun Values ----------
    }
    // ---------- Rain, Wind and Sun ----------

    // ---------- Next Hours ----------
    Rectangle {
        visible: page.weather !== null
        width: parent.width
        height: 92
        radius: Theme.corner(20)
        color: Theme.surface

        Row {
            id: hours
            anchors {
                fill: parent
                margins: 6
            }

            Repeater {
                model: page.weather ? page.hourCount : 0

                Rectangle {
                    id: hour
                    required property int index
                    readonly property var hourly: page.weather.hourly
                    width: hours.width / page.hourCount
                    height: hours.height
                    radius: Theme.corner(15)
                    color: index === 0 ? Theme.surfaceHi : "transparent"

                    Column {
                        anchors.centerIn: parent
                        spacing: 3

                        Label {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: hour.index === 0 ? "Now" : TimeText.hour(hour.hourly.time[hour.index].slice(11, 13))
                            color: hour.index === 0 ? Theme.text : Theme.textMuted
                        }

                        Glyph {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: WeatherStore.icon(hour.hourly.weather_code[hour.index],
                                hour.hourly.is_day[hour.index] === 1)
                            font.pixelSize: 22
                        }

                        SettingsText {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: page.degrees(hour.hourly.temperature_2m[hour.index])
                            font.pixelSize: Theme.fontSizeSmall
                            font.weight: Font.DemiBold
                        }
                    }
                }
            }
        }
    }
    // ---------- Next Hours ----------

    // ---------- Five Days ----------
    Rectangle {
        // ---------- Properties ----------
        visible: page.weather !== null
        width: parent.width
        height: days.height + 20
        radius: Theme.corner(20)
        color: Theme.surface
        // ---------- Properties ----------

        // ---------- Days ----------
        Column {
            // ---------- Properties ----------
            id: days
            x: 16
            y: 10
            width: parent.width - 32
            // ---------- Properties ----------

            // ---------- Day ----------
            Repeater {
                // ---------- Properties ----------
                model: page.dayCount
                // ---------- Properties ----------

                // ---------- Day ----------
                Item {
                    // ---------- Properties ----------
                    id: day
                    required property int index
                    readonly property var daily: page.weather.daily
                    readonly property real low: daily.temperature_2m_min[index]
                    readonly property real high: daily.temperature_2m_max[index]
                    readonly property int rain: daily.precipitation_probability_max[index] ?? 0
                    // Noon, so no time zone can move it to another day
                    readonly property date date: {
                        const parts = daily.time[index].split("-").map(Number);
                        return new Date(parts[0], parts[1] - 1, parts[2], 12);
                    }
                    width: days.width
                    height: 32
                    // ---------- Properties ----------

                    // ---------- Day Name ----------
                    SettingsText {
                        anchors.verticalCenter: parent.verticalCenter
                        text: day.index === 0 ? "Today" : page.names.dayName(day.date.getDay(), Locale.ShortFormat)
                        font.weight: day.index === 0 ? Font.Bold : Font.Normal
                    }
                    // ---------- Day Name ----------

                    // ---------- Day Icon ----------
                    Glyph {
                        x: 58
                        anchors.verticalCenter: parent.verticalCenter
                        text: WeatherStore.icon(day.daily.weather_code[day.index], true)
                        font.pixelSize: 20
                    }
                    // ---------- Day Icon ----------

                    // ---------- Rain Chance ----------
                    Label {
                        x: 90
                        anchors.verticalCenter: parent.verticalCenter
                        visible: day.rain > 0
                        text: day.rain + "%"
                    }
                    // ---------- Rain Chance ----------

                    // ---------- Low Temperature ----------
                    Label {
                        anchors {
                            right: range.left
                            rightMargin: 10
                            verticalCenter: parent.verticalCenter
                        }
                        text: page.degrees(day.low)
                    }
                    // ---------- Low Temperature ----------

                    // ---------- Range ----------
                    // From the coldest to the warmest temperature of all days
                    Rectangle {
                        id: range
                        readonly property real span: Math.max(1, page.warmest - page.coldest)
                        x: 172
                        width: parent.width - x - 44
                        height: 6
                        radius: Theme.corner(3)
                        anchors.verticalCenter: parent.verticalCenter
                        color: Theme.surfaceHi

                        Rectangle {
                            x: Math.min(parent.width - width, parent.width * (day.low - page.coldest) / range.span)
                            width: Math.max(height, parent.width * (day.high - day.low) / range.span)
                            height: parent.height
                            radius: parent.radius
                            color: Theme.accent
                        }
                    }
                    // ---------- Range ----------

                    // ---------- High Temperature ----------
                    SettingsText {
                        anchors {
                            right: parent.right
                            verticalCenter: parent.verticalCenter
                        }
                        text: page.degrees(day.high)
                        font.pixelSize: Theme.fontSizeSmall
                        font.weight: Font.DemiBold
                    }
                    // ---------- High Temperature ----------
                }
                // ---------- Day ----------
            }
            // ---------- Day ----------
        }
        // ---------- Days ----------
    }
    // ---------- Five Days ----------

    // ---------- Source ----------
    Item {
        visible: page.weather !== null || WeatherStore.error !== ""
        width: parent.width
        height: refresh.height

        Label {
            anchors.verticalCenter: parent.verticalCenter
            x: 4
            width: parent.width - refresh.width - 16
            elide: Text.ElideRight
            text: page.weather !== null && WeatherStore.error !== "" ? WeatherStore.error : "Open-Meteo.com"
            color: page.weather !== null && WeatherStore.error !== "" ? Theme.error : Theme.textMuted
        }

        SettingsButton {
            id: refresh
            anchors.right: parent.right
            text: WeatherStore.loading ? "Loading …" : "Refresh"
            enabled: !WeatherStore.loading
            onClicked: WeatherStore.refresh(true)
        }
    }
    // ---------- Source ----------
}

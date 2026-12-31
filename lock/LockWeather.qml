// LockWeather.qml
// Weather now and in the next hours.

// ---------- Imports ----------
import QtQuick
import qs
import qs.lock
import qs.settings.controls
import qs.settings.panels
import qs.config
// ---------- Imports ----------

LockTile {
    // ---------- Properties ----------
    id: tile
    readonly property var weather: WeatherStore.weather
    implicitHeight: 210
    // ---------- Properties ----------

    // ---------- Without Data ----------
    SettingsText {
        visible: tile.weather === null
        anchors.centerIn: parent
        text: WeatherStore.error ? "No weather" : "Loading weather"
        color: Theme.textMuted
    }
    // ---------- Without Data ----------

    // ---------- Now ----------
    Row {
        visible: tile.weather !== null
        spacing: 16

        SettingsText {
            anchors.verticalCenter: parent.verticalCenter
            text: tile.weather ? WeatherStore.icon(tile.weather.current.weather_code,
                tile.weather.current.is_day === 1) : ""
            color: Theme.accent
            font.family: Theme.fontIcon
            font.pixelSize: 48
        }

        Column {
            anchors.verticalCenter: parent.verticalCenter

            SettingsText {
                text: tile.weather ? Math.round(tile.weather.current.temperature_2m) + "°" : ""
                font.pixelSize: 32
                font.weight: Font.Bold
            }

            SettingsText {
                width: tile.width - 2 * tile.padding - 80
                elide: Text.ElideRight
                text: tile.weather ? WeatherStore.describe(tile.weather.current.weather_code) : ""
                color: Theme.textDim
            }
        }
    }
    // ---------- Now ----------

    // ---------- Next Hours ----------
    Row {
        visible: tile.weather !== null
        anchors {
            left: parent.left
            right: parent.right
            bottom: parent.bottom
        }

        Repeater {
            model: tile.weather ? [2, 4, 6, 8] : []

            Column {
                id: hour
                required property int modelData
                readonly property var hours: tile.weather.hourly
                width: parent.width / 4
                spacing: 4

                SettingsText {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: hour.hours.time[hour.modelData] ? TimeText.hour(hour.hours.time[hour.modelData].slice(11, 13)) : ""
                    color: Theme.textMuted
                    font.pixelSize: Theme.fontSizeSmall
                }

                SettingsText {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: WeatherStore.icon(hour.hours.weather_code[hour.modelData], hour.hours.is_day[hour.modelData] === 1)
                    color: Theme.accent
                    font.family: Theme.fontIcon
                    font.pixelSize: 20
                }

                SettingsText {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: Math.round(hour.hours.temperature_2m[hour.modelData]) + "°"
                }
            }
        }
    }
    // ---------- Next Hours ----------
}

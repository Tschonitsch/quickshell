// WeatherButton.qml
// Current weather and temperature, the ring shows the chance of rain in this
// hour. Clicking opens the weather settings.

// ---------- Imports ----------
import QtQuick
import qs
import qs.bar.popouts
import qs.settings.panels
// ---------- Imports ----------

BarButton {
    // ---------- Properties ----------
    id: button
    signal settingsRequested()
    readonly property var now: WeatherStore.weather?.current ?? null

    // Only a cloud until the first answer has arrived
    symbol: true
    ringFraction: (WeatherStore.weather?.hourly?.precipitation_probability[0] ?? 0) / 100
    text: now ? WeatherStore.icon(now.weather_code, now.is_day === 1) : "\udb81\udd90"
    value: now ? Math.round(now.temperature_2m) + "°" : ""
    color: now ? Theme.accent : Theme.textMuted
    // ---------- Properties ----------
    // ---------- Details ----------
    details: Component {
        WeatherPopout {
            onSettingsRequested: button.settingsRequested()
        }
    }
    // ---------- Details ----------

    // ---------- On Clicked ----------
    onClicked: settingsRequested()
    // ---------- On Clicked ----------
}

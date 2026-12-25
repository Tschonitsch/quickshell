// WeatherButton.qml
// Current weather and temperature. Clicking opens the weather settings.

import QtQuick
import qs
import qs.bar.popouts
import qs.settings.panels

BarButton {
    id: button
    signal settingsRequested()
    readonly property var now: WeatherStore.weather?.current ?? null

    // Only a cloud until the first answer has arrived
    text: now ? WeatherStore.icon(now.weather_code, now.is_day === 1) + " " + Math.round(now.temperature_2m) + "°"
        : "\udb81\udd90"
    pixelSize: Theme.fontSizeBar + (now ? 2 : 4)
    color: now ? Theme.accent : Theme.textMuted
    details: Component {
        WeatherPopout {
            onSettingsRequested: button.settingsRequested()
        }
    }

    onClicked: settingsRequested()
}

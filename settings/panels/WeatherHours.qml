// WeatherHours.qml
// All 24 hours of one day: icon, temperature as a curve and chance of rain.

// ---------- Imports ----------
import QtQuick
import qs
import qs.settings.controls
import qs.settings.panels
import qs.config
// ---------- Imports ----------

Item {
    // ---------- Properties ----------
    id: chart
    property var week: null             // all hours of the week, see WeatherStore.qml
    property int day: 0                 // counted from the first day of "week"
    property int today: 0
    property int every: 1               // where it is narrow, only every so many hours are labeled
    property int currentHour: -1        // today, earlier ones are dimmed
    readonly property int first: day * 24
    readonly property real step: width / 24
    readonly property var temperatures: week?.temperature_2m.slice(first, first + 24) ?? []
    readonly property real coldest: Math.min(...temperatures)
    readonly property real warmest: Math.max(...temperatures)
    // ---------- Properties ----------

    // ---------- Curve ----------
    readonly property int curveTop: 58
    readonly property int curveHeight: 42

    // A nearly constant day stays nearly flat.
    function pointY(value) {
        const range = Math.max(4, warmest - coldest);
        const middle = (warmest + coldest) / 2;
        return curveTop + curveHeight * (0.5 - (value - middle) / range);
    }

    implicitHeight: 134
    onTemperaturesChanged: curve.requestPaint()

    Connections {
        target: Theme
        function onAccentChanged() { curve.requestPaint(); }
    }

    Canvas {
        id: curve
        anchors.fill: parent
        onWidthChanged: requestPaint()
        onPaint: {
            const ctx = getContext("2d");
            ctx.reset();
            ctx.lineWidth = 2;
            ctx.lineJoin = "round";
            ctx.strokeStyle = Theme.accent;
            ctx.beginPath();
            chart.temperatures.forEach((value, hour) => ctx.lineTo((hour + 0.5) * chart.step, chart.pointY(value)));
            ctx.stroke();
        }
    }
    // ---------- Curve ----------

    // ---------- Hours ----------
    Repeater {
        model: chart.temperatures.length

        Item {
            id: hour
            required property int index
            readonly property int at: chart.first + index
            readonly property bool isNow: chart.day === chart.today && index === chart.currentHour
            readonly property bool labeled: index % chart.every === 0
            x: index * chart.step
            width: chart.step
            height: chart.height
            opacity: chart.day < chart.today || chart.day === chart.today && index < chart.currentHour ? 0.45 : 1

            Rectangle {
                visible: hour.isNow
                width: parent.width
                height: parent.height
                radius: Theme.corner(10)
                color: Qt.alpha(Theme.accent, 0.14)
            }

            SettingsText {
                visible: hour.labeled
                y: 4
                anchors.horizontalCenter: parent.horizontalCenter
                text: TimeText.hour(hour.index)
                color: hour.isNow ? Theme.accent : Theme.textMuted
                font.pixelSize: 10
            }

            SettingsText {
                visible: hour.labeled
                y: 17
                anchors.horizontalCenter: parent.horizontalCenter
                text: WeatherStore.icon(chart.week.weather_code[hour.at], chart.week.is_day[hour.at] === 1)
                color: Theme.accent
                font.family: Theme.fontIcon
                font.pixelSize: 16
            }

            SettingsText {
                visible: hour.labeled
                y: chart.pointY(chart.temperatures[hour.index]) - 17
                anchors.horizontalCenter: parent.horizontalCenter
                text: Math.round(chart.temperatures[hour.index]) + "°"
                font.pixelSize: 10
                font.weight: Font.DemiBold
            }

            Rectangle {
                y: chart.pointY(chart.temperatures[hour.index]) - 2.5
                anchors.horizontalCenter: parent.horizontalCenter
                width: 5
                height: 5
                radius: 2.5
                color: Theme.accent
            }
        }
    }
    // ---------- Hours ----------

    // ---------- Rain ----------
    // Highest chance of every three hours, single ones would have no room.
    Repeater {
        model: chart.temperatures.length / 3

        SettingsText {
            required property int index
            readonly property int at: chart.first + index * 3
            readonly property int chance: Math.max(...chart.week.precipitation_probability.slice(at, at + 3))
            x: (index * 3 + 1.5) * chart.step - width / 2
            y: chart.height - 20
            text: "\uf043 " + chance + "%"
            color: chance >= 50 ? Theme.accent : Theme.textMuted
            font.pixelSize: 10
        }
    }
    // ---------- Rain ----------
}

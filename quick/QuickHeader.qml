// QuickHeader.qml
// Time and date on the left, the weather on the right. The pencil beside the
// time lets the tiles below be moved and taken away, the plus beside it adds.

// ---------- Imports ----------
import QtQuick
import Quickshell
import qs
import qs.settings.controls
import qs.settings.panels
import qs.config
// ---------- Imports ----------

Item {
    // ---------- Properties ----------
    id: header
    signal pageRequested(string page)     // title of a settings page
    property bool editing: false
    signal editClicked()
    property bool adding: false
    signal addClicked()
    readonly property var weather: WeatherStore.weather

    implicitHeight: time.height
    // ---------- Properties ----------

    // ---------- Clock ----------
    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }
    // ---------- Clock ----------

    // ---------- On Completed ----------
    // Asks the service at most every 15 minutes, see WeatherStore.qml.
    Component.onCompleted: WeatherStore.refresh()
    // ---------- On Completed ----------

    // ---------- Under the Mouse ----------
    Repeater {
        model: [{ item: time, over: timeHover.hovered && !editHover.hovered && !addHover.hovered }, { item: sky, over: skyHover.hovered }]

        Rectangle {
            required property var modelData
            x: modelData.item.x - 8
            y: modelData.item.y - 2
            width: modelData.item.width + 16
            height: modelData.item.height + 4
            radius: Theme.corner(16)
            color: Theme.surface
            visible: modelData.over
        }
    }
    // ---------- Under the Mouse ----------

    // ---------- Time ----------
    Column {
        id: time
        x: 4

        SettingsText {
            id: digits
            text: TimeText.time(clock.date)
            color: Theme.accent
            font.pixelSize: 44
            font.weight: Font.Bold
        }

        SettingsText {
            text: clock.date.toLocaleDateString(Qt.locale("en_US"), "dddd, d MMMM")
            color: Theme.textMuted
        }

        TapHandler {
            onTapped: header.pageRequested("Calendar")
        }
        HoverHandler {
            id: timeHover
            cursorShape: Qt.PointingHandCursor
        }
    }
    // ---------- Time ----------

    // ---------- Arranging the Tiles ----------
    SettingsButton {
        id: edit
        x: time.x + digits.width + 14
        y: time.y + (digits.height - height) / 2
        text: header.editing ? "\uf00c" : "\uf040"        // check, pencil
        onClicked: header.editClicked()
        HoverHandler {
            id: editHover
        }
    }

    SettingsButton {
        id: add
        visible: header.editing
        x: edit.x + edit.width + 6
        y: edit.y
        text: "\uf067"      // plus
        selected: header.adding
        onClicked: header.addClicked()
        HoverHandler {
            id: addHover
        }
    }
    // ---------- Arranging the Tiles ----------

    // ---------- Weather ----------
    Column {
        id: sky
        visible: header.weather !== null
        anchors {
            right: parent.right
            rightMargin: 4
            verticalCenter: parent.verticalCenter
        }
        spacing: 4

        Row {
            anchors.right: parent.right
            spacing: 10

            SettingsText {
                anchors.verticalCenter: parent.verticalCenter
                text: header.weather ? WeatherStore.icon(header.weather.current.weather_code,
                    header.weather.current.is_day === 1) : ""
                color: Theme.accent
                font.family: Theme.fontIcon
                font.pixelSize: 30
            }

            SettingsText {
                anchors.verticalCenter: parent.verticalCenter
                text: header.weather ? Math.round(header.weather.current.temperature_2m) + "°" : ""
                font.pixelSize: 26
                font.weight: Font.Bold
            }
        }

        SettingsText {
            anchors.right: parent.right
            text: header.weather ? WeatherStore.describe(header.weather.current.weather_code) : ""
            color: Theme.textMuted
        }

        TapHandler {
            onTapped: header.pageRequested("Weather")
        }
        HoverHandler {
            id: skyHover
            cursorShape: Qt.PointingHandCursor
        }
    }
    // ---------- Weather ----------
}

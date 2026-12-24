// DashboardOverview.qml
// Time, weather, month, user and media player.

import QtQuick
import Quickshell
import Quickshell.Io
import qs
import qs.bar.popouts
import qs.settings.controls
import qs.settings.panels

Item {
    id: overview
    property var player: null
    signal pageRequested(string page)     // title of a settings page
    signal playerRequested()              // show the app that plays
    readonly property int spacing: 12
    readonly property int topHeight: 136
    readonly property var names: Qt.locale("en_US")

    // ---------- Data ----------
    property string systemName
    property string uptime

    function updateUptime() {
        const minutes = Math.floor(parseFloat(uptimeFile.read()) / 60);
        if (isNaN(minutes))
            return;
        const days = Math.floor(minutes / 1440);
        uptime = (days > 0 ? days + " d " : "") + Math.floor(minutes % 1440 / 60) + " h " + minutes % 60 + " min";
    }

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
        onDateChanged: overview.updateUptime()
    }

    StatFile {
        id: uptimeFile
        path: "/proc/uptime"
    }

    StatFile {
        id: releaseFile
        path: "/etc/os-release"
    }

    Component.onCompleted: {
        systemName = releaseFile.read().match(/^PRETTY_NAME="?([^"\n]+)/m)?.[1] ?? "Linux";
        updateUptime();
        // Asks the service at most every 15 minutes, see WeatherStore.qml.
        WeatherStore.refresh();
    }

    // ---------- Time ----------
    DashboardCard {
        id: timeCard
        onClicked: overview.pageRequested("Clock")
        width: 218
        height: overview.topHeight

        Column {
            anchors.centerIn: parent
            spacing: 2

            SettingsText {
                anchors.horizontalCenter: parent.horizontalCenter
                text: Qt.formatDateTime(clock.date, "HH:mm")
                color: Theme.accent
                font.pixelSize: 46
                font.weight: Font.Bold
            }

            SettingsText {
                anchors.horizontalCenter: parent.horizontalCenter
                text: clock.date.toLocaleDateString(overview.names, "dddd")
            }

            SettingsText {
                anchors.horizontalCenter: parent.horizontalCenter
                text: clock.date.toLocaleDateString(overview.names, "d MMMM yyyy")
                color: Theme.textMuted
                font.pixelSize: Theme.fontSizeSmall
            }
        }
    }

    // ---------- Weather ----------
    DashboardCard {
        id: weatherCard
        onClicked: overview.pageRequested("Weather")
        readonly property var weather: WeatherStore.weather

        anchors {
            top: timeCard.bottom
            topMargin: overview.spacing
            bottom: parent.bottom
        }
        width: timeCard.width

        Column {
            visible: weatherCard.weather !== null
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width
            spacing: 4

            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: 12

                SettingsText {
                    anchors.verticalCenter: parent.verticalCenter
                    text: weatherCard.weather ? WeatherStore.icon(weatherCard.weather.current.weather_code,
                        weatherCard.weather.current.is_day === 1) : ""
                    color: Theme.accent
                    font.family: Theme.fontIcon
                    font.pixelSize: 54
                }

                SettingsText {
                    anchors.verticalCenter: parent.verticalCenter
                    text: weatherCard.weather
                        ? Math.round(weatherCard.weather.current.temperature_2m) + "°" : ""
                    font.pixelSize: 36
                    font.weight: Font.Bold
                }
            }

            Repeater {
                model: weatherCard.weather ? [
                    WeatherStore.describe(weatherCard.weather.current.weather_code),
                    "Max " + Math.round(weatherCard.weather.daily.temperature_2m_max[0])
                        + "° · Min " + Math.round(weatherCard.weather.daily.temperature_2m_min[0]) + "°",
                    WeatherStore.place?.name ?? ""
                ] : []

                SettingsText {
                    required property string modelData
                    required property int index
                    width: parent.width
                    horizontalAlignment: Text.AlignHCenter
                    elide: Text.ElideRight
                    text: modelData
                    color: index === 0 ? Theme.text : Theme.textMuted
                    font.pixelSize: index === 0 ? Theme.fontSizeNormal : Theme.fontSizeSmall
                }
            }
        }

        SettingsText {
            visible: weatherCard.weather === null
            anchors.centerIn: parent
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.Wrap
            text: WeatherStore.error || "Loading weather…"
            color: Theme.textMuted
            font.pixelSize: Theme.fontSizeSmall
        }
    }

    // ---------- Month ----------
    DashboardCard {
        id: monthCard
        onClicked: overview.pageRequested("Calendar")
        readonly property int year: clock.date.getFullYear()
        readonly property int month: clock.date.getMonth()
        // Monday on or before the first day. Noon, so daylight saving never
        // moves a date to another day.
        readonly property int offset: (new Date(year, month, 1, 12).getDay() + 6) % 7

        anchors {
            left: timeCard.right
            leftMargin: overview.spacing
            right: userCard.left
            rightMargin: overview.spacing
            top: parent.top
            bottom: parent.bottom
        }

        Column {
            anchors.fill: parent
            spacing: 10

            SettingsText {
                id: monthName
                anchors.horizontalCenter: parent.horizontalCenter
                text: overview.names.standaloneMonthName(monthCard.month) + " " + monthCard.year
                color: Theme.accent
                font.pixelSize: Theme.fontSizeLarge
                font.weight: Font.Bold
            }

            Grid {
                id: days
                readonly property real cellWidth: width / 7
                readonly property real cellHeight: (parent.height - monthName.height - parent.spacing) / 7
                width: parent.width
                columns: 7

                // First row: weekdays, then six weeks
                Repeater {
                    model: 49

                    Item {
                        id: cell
                        required property int index
                        readonly property bool header: index < 7
                        readonly property date date:
                            new Date(monthCard.year, monthCard.month, index - 6 - monthCard.offset, 12)
                        readonly property bool inMonth: date.getMonth() === monthCard.month
                        readonly property bool today: !header
                            && date.toDateString() === clock.date.toDateString()

                        width: days.cellWidth
                        height: days.cellHeight

                        Rectangle {
                            visible: cell.today
                            anchors.centerIn: parent
                            width: Math.min(parent.width, parent.height) - 2
                            height: width
                            radius: Theme.corner(width / 2)
                            color: Theme.accent
                        }

                        SettingsText {
                            anchors.centerIn: parent
                            text: cell.header
                                ? overview.names.standaloneDayName((cell.index + 1) % 7, Locale.ShortFormat).slice(0, 2)
                                : cell.date.getDate()
                            color: cell.today ? Theme.accentText : cell.header ? Theme.textMuted : Theme.text
                            opacity: cell.header || cell.inMonth ? 1 : 0.35
                            font.pixelSize: cell.header ? Theme.fontSizeSmall : Theme.fontSizeNormal
                            font.weight: cell.today ? Font.Bold : Font.Normal
                        }
                    }
                }
            }
        }
    }

    // ---------- User ----------
    DashboardCard {
        id: userCard
        onClicked: overview.pageRequested("System Info")
        anchors.right: parent.right
        width: 246
        height: overview.topHeight

        Column {
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width
            spacing: 10

            Repeater {
                model: [
                    { glyph: "\uf007", text: Quickshell.env("USER") ?? "" },
                    { glyph: overview.systemName.startsWith("Arch") ? "\uf303" : "\uf17c", text: overview.systemName },
                    { glyph: "\uf017", text: "up " + overview.uptime }
                ]

                Row {
                    id: line
                    required property var modelData
                    required property int index
                    width: parent.width
                    spacing: 12

                    SettingsText {
                        width: 24
                        anchors.verticalCenter: parent.verticalCenter
                        horizontalAlignment: Text.AlignHCenter
                        text: line.modelData.glyph
                        color: Theme.accent
                        font.family: Theme.fontIcon
                        font.pixelSize: 18
                    }

                    SettingsText {
                        width: parent.width - 36
                        anchors.verticalCenter: parent.verticalCenter
                        elide: Text.ElideRight
                        text: line.modelData.text
                        font.pixelSize: line.index === 0 ? Theme.fontSizeLarge : Theme.fontSizeNormal
                        font.weight: line.index === 0 ? Font.Bold : Font.Normal
                    }
                }
            }
        }
    }

    // ---------- Media ----------
    DashboardCard {
        id: mediaCard
        onClicked: overview.player ? overview.playerRequested() : overview.pageRequested("Audio")
        anchors {
            right: parent.right
            top: userCard.bottom
            topMargin: overview.spacing
            bottom: parent.bottom
        }
        width: userCard.width

        // ---------- Cover ----------
        Rectangle {
            id: cover
            width: 84
            height: 84
            radius: Theme.corner(14)
            color: Theme.surfaceHi
            clip: true

            SettingsText {
                visible: art.status !== Image.Ready
                anchors.centerIn: parent
                text: "\uf001"
                color: Theme.textMuted
                font.family: Theme.fontIcon
                font.pixelSize: 30
            }

            Image {
                id: art
                anchors.fill: parent
                source: overview.player?.trackArtUrl ?? ""
                sourceSize: Qt.size(168, 168)
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
            }
        }

        // ---------- Title ----------
        Column {
            anchors {
                left: cover.right
                leftMargin: 14
                right: parent.right
                verticalCenter: cover.verticalCenter
            }
            spacing: 3

            SettingsText {
                width: parent.width
                wrapMode: Text.Wrap
                maximumLineCount: 2
                elide: Text.ElideRight
                text: overview.player ? overview.player.trackTitle || "Unknown title" : "Nothing playing"
                font.weight: Font.Bold
            }

            SettingsText {
                visible: text !== ""
                width: parent.width
                elide: Text.ElideRight
                text: overview.player?.trackArtist ?? ""
                color: Theme.textMuted
                font.pixelSize: Theme.fontSizeSmall
            }

            SettingsText {
                visible: text !== ""
                width: parent.width
                elide: Text.ElideRight
                text: overview.player?.identity ?? ""
                color: Theme.accent
                font.pixelSize: Theme.fontSizeSmall
            }
        }

        // ---------- Playback ----------
        Row {
            anchors {
                horizontalCenter: parent.horizontalCenter
                bottom: parent.bottom
                bottomMargin: 4
            }
            spacing: 10

            SettingsButton {
                text: "\uf048"
                enabled: overview.player?.canGoPrevious ?? false
                onClicked: overview.player.previous()
            }

            SettingsButton {
                width: 56
                selected: true
                text: overview.player?.isPlaying ? "\uf04c" : "\uf04b"
                enabled: overview.player?.canTogglePlaying ?? false
                onClicked: overview.player.togglePlaying()
            }

            SettingsButton {
                text: "\uf051"
                enabled: overview.player?.canGoNext ?? false
                onClicked: overview.player.next()
            }
        }
    }
}

// DashboardOverview.qml
// Media player over the cover of the song with the weather in the corner, below
// it three lines of the lyrics.

import QtQuick
import Quickshell.Widgets
import qs
import qs.bar
import qs.bar.popouts
import qs.settings.controls
import qs.settings.panels

Item {
    id: overview
    property var player: null           // MprisPlayer
    property var players: []            // all that can be picked
    signal pageRequested(string page)     // title of a settings page
    signal playerRequested()              // show the app that plays
    readonly property int margin: 24

    // Asks the service at most every 15 minutes, see WeatherStore.qml.
    Component.onCompleted: WeatherStore.refresh()

    PlayerPosition {
        id: time
        player: overview.player
    }

    // ---------- Player ----------
    ClippingRectangle {
        anchors {
            left: parent.left
            right: parent.right
            top: parent.top
            bottom: lyrics.top
            bottomMargin: 12
        }
        radius: Theme.corner(28)
        color: Theme.surface

        // ---------- Cover ----------
        SettingsText {
            visible: art.status !== Image.Ready
            anchors.centerIn: parent
            text: "\uf001"
            color: Theme.textMuted
            opacity: 0.5
            font.family: Theme.fontIcon
            font.pixelSize: 96
        }

        Image {
            id: art
            anchors.fill: parent
            source: overview.player?.trackArtUrl ?? ""
            sourceSize.width: 1000
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
            // The old cover stays until the next one is there.
            retainWhileLoading: true
        }

        // Keeps the text readable on every cover, the middle stays clear.
        Rectangle {
            visible: art.status === Image.Ready
            anchors.fill: parent
            gradient: Gradient {
                GradientStop { position: 0; color: Qt.alpha(Theme.bg, 0.85) }
                GradientStop { position: 0.35; color: Qt.alpha(Theme.bg, 0.6) }
                GradientStop { position: 0.6; color: Qt.alpha(Theme.bg, 0.2) }
                GradientStop { position: 1; color: Qt.alpha(Theme.bg, 0.92) }
            }
        }

        // Below everything else that can be clicked
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: overview.player ? overview.playerRequested() : overview.pageRequested("Audio")
        }

        // ---------- Title ----------
        Column {
            anchors {
                left: parent.left
                top: parent.top
                right: weatherChip.left
                margins: overview.margin
            }
            spacing: 4

            SettingsText {
                width: parent.width
                wrapMode: Text.Wrap
                maximumLineCount: 2
                elide: Text.ElideRight
                text: overview.player ? overview.player.trackTitle || "Unknown title" : "Nothing playing"
                font.pixelSize: 28
                font.weight: Font.Bold
            }

            SettingsText {
                visible: text !== ""
                width: parent.width
                elide: Text.ElideRight
                text: overview.player?.trackArtist ?? ""
                font.pixelSize: Theme.fontSizeLarge
            }
        }

        // ---------- Weather ----------
        Rectangle {
            id: weatherChip
            readonly property var now: WeatherStore.weather?.current ?? null
            anchors {
                top: parent.top
                right: parent.right
                margins: overview.margin
            }
            width: weatherRow.width + 36
            height: 44
            radius: Theme.corner(height / 2)
            color: weatherMouse.containsMouse ? Theme.surfaceHi : Theme.bg

            Behavior on color {
                ColorAnimation { duration: Theme.animMed }
            }

            Row {
                id: weatherRow
                anchors.centerIn: parent
                spacing: 10

                SettingsText {
                    visible: weatherChip.now !== null
                    anchors.verticalCenter: parent.verticalCenter
                    text: weatherChip.now ? WeatherStore.icon(weatherChip.now.weather_code,
                        weatherChip.now.is_day === 1) : ""
                    color: Theme.accent
                    font.family: Theme.fontIcon
                    font.pixelSize: 22
                }

                SettingsText {
                    visible: weatherChip.now !== null
                    anchors.verticalCenter: parent.verticalCenter
                    text: weatherChip.now ? Math.round(weatherChip.now.temperature_2m) + "°" : ""
                    font.pixelSize: 18
                    font.weight: Font.Bold
                }

                SettingsText {
                    anchors.verticalCenter: parent.verticalCenter
                    text: weatherChip.now ? WeatherStore.describe(weatherChip.now.weather_code)
                        : WeatherStore.error ? "No weather" : "Loading weather"
                    color: Theme.textDim
                }
            }

            MouseArea {
                id: weatherMouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: overview.pageRequested("Weather")
            }
        }

        // ---------- Player Choice ----------
        // Only when there is something to choose. "Auto" shows what plays.
        Flow {
            id: choice
            readonly property bool picked: overview.players.some(entry => entry.dbusName === PlayerChoice.name)
            visible: overview.players.length > 1
            anchors {
                left: parent.left
                right: parent.right
                bottom: buttons.top
                leftMargin: overview.margin
                rightMargin: overview.margin
                bottomMargin: 14
            }
            spacing: 8

            // Two windows of one program have the same name, then the title
            // tells them apart.
            function label(entry) {
                const twice = overview.players.filter(other => other.identity === entry.identity).length > 1;
                const text = (twice && entry.trackTitle) || entry.identity || "Player";
                return text.length > 22 ? text.slice(0, 21) + "…" : text;
            }

            SettingsButton {
                text: "Auto"
                selected: !choice.picked
                onClicked: PlayerChoice.name = ""
            }

            Repeater {
                model: overview.players

                SettingsButton {
                    required property var modelData
                    text: choice.label(modelData)
                    selected: modelData.dbusName === PlayerChoice.name
                    onClicked: PlayerChoice.name = modelData.dbusName
                }
            }
        }

        // ---------- Playback ----------
        Row {
            id: buttons
            visible: overview.player !== null
            anchors {
                left: parent.left
                bottom: parent.bottom
                margins: overview.margin
            }
            spacing: 10

            SettingsButton {
                anchors.verticalCenter: parent.verticalCenter
                text: "\uf048"
                enabled: overview.player?.canGoPrevious ?? false
                onClicked: overview.player.previous()
            }

            SettingsButton {
                width: 76
                height: 48
                selected: true
                text: overview.player?.isPlaying ? "\uf04c" : "\uf04b"
                enabled: overview.player?.canTogglePlaying ?? false
                onClicked: overview.player.togglePlaying()
            }

            SettingsButton {
                anchors.verticalCenter: parent.verticalCenter
                text: "\uf051"
                enabled: overview.player?.canGoNext ?? false
                onClicked: overview.player.next()
            }
        }

        // ---------- Progress ----------
        Item {
            visible: overview.player !== null && time.length > 0
            anchors {
                left: buttons.right
                leftMargin: overview.margin
                right: parent.right
                rightMargin: overview.margin
                verticalCenter: buttons.verticalCenter
            }
            height: 30

            Rectangle {
                id: track
                anchors {
                    left: parent.left
                    right: numbers.left
                    rightMargin: 16
                    verticalCenter: parent.verticalCenter
                }
                height: 8
                radius: Theme.corner(4)
                color: Qt.alpha(Theme.text, 0.22)

                Rectangle {
                    width: Math.max(height, parent.width * time.level)
                    height: parent.height
                    radius: parent.radius
                    color: Theme.accent
                }
            }

            SettingsText {
                id: numbers
                anchors {
                    right: parent.right
                    verticalCenter: parent.verticalCenter
                }
                text: time.clock(time.position) + " / " + time.clock(time.length)
            }

            MouseArea {
                anchors {
                    left: track.left
                    right: track.right
                    top: parent.top
                    bottom: parent.bottom
                }
                enabled: overview.player?.canSeek ?? false
                cursorShape: Qt.PointingHandCursor
                onClicked: event => time.seek(event.x / width * time.length)
            }
        }
    }

    // ---------- Lyrics ----------
    DashboardLyrics {
        id: lyrics
        anchors {
            left: parent.left
            right: parent.right
            bottom: parent.bottom
        }
        player: overview.player
        position: time.position
        onSeekRequested: seconds => time.seek(seconds)
    }
}

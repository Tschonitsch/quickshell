// DashboardMusic.qml
// Media player with the lyrics of the song. Lyrics with times follow the song,
// a click on a line jumps there.

import QtQuick
import qs
import qs.bar.popouts
import qs.settings.controls

Item {
    id: music
    property var player: null           // MprisPlayer
    signal pageRequested(string page)     // title of a settings page
    signal playerRequested()              // show the app that plays

    // ---------- Position ----------
    // Players do not report their position by themselves.
    property real position: 0
    readonly property real length: player?.lengthSupported ? player.length : 0

    function update() {
        position = player?.position ?? 0;
    }

    function seek(seconds) {
        if (!player?.canSeek)
            return;
        player.position = seconds;
        position = seconds;
    }

    function clock(seconds) {
        const whole = Math.max(0, Math.floor(seconds));
        return Math.floor(whole / 60) + ":" + String(whole % 60).padStart(2, "0");
    }

    onPlayerChanged: update()

    Timer {
        interval: 200
        running: music.player !== null
        repeat: true
        triggeredOnStart: true
        onTriggered: music.update()
    }

    SongLyrics {
        id: lyrics
        player: music.player
    }

    // ---------- Player ----------
    DashboardCard {
        id: playerCard
        onClicked: music.player ? music.playerRequested() : music.pageRequested("Audio")
        width: 270
        height: parent.height

        Rectangle {
            id: cover
            anchors.horizontalCenter: parent.horizontalCenter
            width: 150
            height: 150
            radius: Theme.corner(18)
            color: Theme.surfaceHi
            clip: true

            SettingsText {
                visible: art.status !== Image.Ready
                anchors.centerIn: parent
                text: "\uf001"
                color: Theme.textMuted
                font.family: Theme.fontIcon
                font.pixelSize: 48
            }

            Image {
                id: art
                anchors.fill: parent
                source: music.player?.trackArtUrl ?? ""
                sourceSize: Qt.size(300, 300)
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
            }
        }

        // ---------- Title ----------
        Column {
            anchors {
                top: cover.bottom
                topMargin: 12
                left: parent.left
                right: parent.right
            }
            spacing: 3

            Repeater {
                model: [
                    music.player ? music.player.trackTitle || "Unknown title" : "Nothing playing",
                    music.player?.trackArtist ?? "",
                    music.player?.trackAlbum ?? ""
                ]

                SettingsText {
                    required property string modelData
                    required property int index
                    visible: text !== ""
                    width: parent.width
                    horizontalAlignment: Text.AlignHCenter
                    elide: Text.ElideRight
                    text: modelData
                    color: index === 0 ? Theme.text : Theme.textMuted
                    font.pixelSize: index === 0 ? Theme.fontSizeLarge : Theme.fontSizeSmall
                    font.weight: index === 0 ? Font.Bold : Font.Normal
                }
            }
        }

        // ---------- Progress ----------
        Item {
            id: progress
            readonly property real level: music.length > 0
                ? Math.max(0, Math.min(1, music.position / music.length)) : 0
            visible: music.length > 0
            anchors {
                left: parent.left
                right: parent.right
                bottom: buttons.top
                bottomMargin: 6
            }
            height: 26

            SettingsText {
                id: passed
                width: 38
                anchors.verticalCenter: parent.verticalCenter
                text: music.clock(music.position)
                color: Theme.textMuted
                font.pixelSize: Theme.fontSizeSmall
            }

            SettingsText {
                id: total
                width: 38
                anchors {
                    right: parent.right
                    verticalCenter: parent.verticalCenter
                }
                horizontalAlignment: Text.AlignRight
                text: music.clock(music.length)
                color: Theme.textMuted
                font.pixelSize: Theme.fontSizeSmall
            }

            Rectangle {
                id: track
                anchors {
                    left: passed.right
                    leftMargin: 6
                    right: total.left
                    rightMargin: 6
                    verticalCenter: parent.verticalCenter
                }
                height: 6
                radius: Theme.corner(3)
                color: Theme.surfaceHi

                Rectangle {
                    width: parent.width * progress.level
                    height: parent.height
                    radius: Theme.corner(3)
                    color: Theme.accent
                }
            }

            MouseArea {
                anchors.fill: track
                anchors.margins: -10
                enabled: music.player?.canSeek ?? false
                cursorShape: Qt.PointingHandCursor
                onClicked: event => music.seek(
                    Math.max(0, Math.min(1, (event.x - 10) / track.width)) * music.length)
            }
        }

        // ---------- Playback ----------
        Row {
            id: buttons
            anchors {
                horizontalCenter: parent.horizontalCenter
                bottom: parent.bottom
            }
            spacing: 10

            SettingsButton {
                text: "\uf048"
                enabled: music.player?.canGoPrevious ?? false
                onClicked: music.player.previous()
            }

            SettingsButton {
                width: 56
                selected: true
                text: music.player?.isPlaying ? "\uf04c" : "\uf04b"
                enabled: music.player?.canTogglePlaying ?? false
                onClicked: music.player.togglePlaying()
            }

            SettingsButton {
                text: "\uf051"
                enabled: music.player?.canGoNext ?? false
                onClicked: music.player.next()
            }
        }
    }

    // ---------- Lyrics ----------
    Rectangle {
        anchors {
            left: playerCard.right
            leftMargin: 12
            right: parent.right
            top: parent.top
            bottom: parent.bottom
        }
        radius: Theme.corner(20)
        color: Theme.surface

        // ---------- With Times ----------
        ListView {
            id: list
            visible: lyrics.lines.length > 0
            anchors {
                fill: parent
                margins: 16
                bottomMargin: 34
            }
            clip: true
            spacing: 10
            model: lyrics.lines
            // The current line stays in the middle.
            currentIndex: {
                let index = -1;
                while (index + 1 < lyrics.lines.length && lyrics.lines[index + 1].time <= music.position + 0.2)
                    index++;
                return index;
            }
            highlightRangeMode: ListView.ApplyRange
            preferredHighlightBegin: height / 2 - 20
            preferredHighlightEnd: height / 2 + 20
            highlightMoveDuration: 400
            highlightMoveVelocity: -1

            delegate: SettingsText {
                id: line
                required property var modelData
                required property int index
                readonly property bool current: ListView.isCurrentItem
                width: list.width
                wrapMode: Text.Wrap
                horizontalAlignment: Text.AlignHCenter
                text: modelData.text || "\u266a"
                color: current ? Theme.accent : lineMouse.containsMouse ? Theme.text : Theme.textMuted
                opacity: current ? 1 : 0.75
                font.pixelSize: Theme.fontSizeLarge
                font.weight: current ? Font.Bold : Font.Normal

                Behavior on color {
                    ColorAnimation { duration: 200 }
                }

                MouseArea {
                    id: lineMouse
                    anchors.fill: parent
                    enabled: music.player?.canSeek ?? false
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: music.seek(line.modelData.time)
                }
            }
        }

        // ---------- Without Times ----------
        Flickable {
            visible: lyrics.plain !== ""
            anchors.fill: list
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            contentHeight: plainText.height

            SettingsText {
                id: plainText
                width: parent.width
                wrapMode: Text.Wrap
                horizontalAlignment: Text.AlignHCenter
                lineHeight: 1.3
                text: lyrics.plain
            }
        }

        // ---------- Nothing or Source ----------
        SettingsText {
            visible: !list.visible && lyrics.plain === ""
            anchors.centerIn: parent
            text: !music.player ? "Nothing playing" : lyrics.loading ? "Searching lyrics…"
                : lyrics.error || "No lyrics found"
            color: Theme.textMuted
        }

        SettingsText {
            visible: lyrics.source !== ""
            anchors {
                right: parent.right
                rightMargin: 18
                bottom: parent.bottom
                bottomMargin: 10
            }
            text: lyrics.source
            color: Theme.textMuted
            opacity: 0.7
            font.pixelSize: Theme.fontSizeBadge
        }
    }
}

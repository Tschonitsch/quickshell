// QuickMedia.qml
// Large player: cover, title, progress, buttons and the lyrics below, which get
// the remaining height. Above it the choice between several players. A click on the cover shows the app that plays.

// ---------- Imports ----------
import QtQuick
import Quickshell.Widgets
import qs
import qs.bar
import qs.bar.popouts
import qs.settings.controls
// ---------- Imports ----------

Rectangle {
    // ---------- Properties ----------
    id: card
    property var player: null           // MprisPlayer
    property var players: []            // all that can be picked
    signal clicked()
    readonly property int padding: 16

    radius: Theme.corner(20)
    color: Theme.surface
    // ---------- Properties ----------

    // ---------- Time ----------
    PlayerPosition {
        id: time
        player: card.player
    }
    // ---------- Time ----------

    // ---------- Player Choice ----------
    // Only when there is something to choose. "Auto" shows what plays.
    Flow {
        id: choice
        readonly property bool picked: card.players.some(entry => entry.dbusName === PlayerChoice.name)
        readonly property real space: visible ? height + 12 : 0
        visible: card.players.length > 1
        x: card.padding
        y: card.padding
        width: card.width - 2 * card.padding
        spacing: 8

        // Two windows of one program have the same name, then the title tells
        // them apart.
        function label(entry) {
            const twice = card.players.filter(other => other.identity === entry.identity).length > 1;
            const text = (twice && entry.trackTitle) || entry.identity || "Player";
            return text.length > 22 ? text.slice(0, 21) + "…" : text;
        }

        SettingsButton {
            text: "Auto"
            selected: !choice.picked
            onClicked: PlayerChoice.name = ""
        }

        Repeater {
            model: card.players

            SettingsButton {
                required property var modelData
                text: choice.label(modelData)
                selected: modelData.dbusName === PlayerChoice.name
                onClicked: PlayerChoice.name = modelData.dbusName
            }
        }
    }
    // ---------- Player Choice ----------

    // ---------- Cover ----------
    ClippingRectangle {
        id: cover
        anchors.horizontalCenter: parent.horizontalCenter
        y: card.padding + choice.space
        // Smaller when there is little height, so the lyrics still fit
        width: Math.max(64, Math.min(card.width - 2 * card.padding, card.height - 330 - choice.space))
        height: width
        radius: Theme.corner(20)
        color: Theme.surfaceHi

        SettingsText {
            visible: art.status !== Image.Ready
            anchors.centerIn: parent
            text: "\uf001"
            color: Theme.textMuted
            opacity: 0.5
            font.family: Theme.fontIcon
            font.pixelSize: Math.round(cover.width / 4)
        }

        Image {
            id: art
            anchors.fill: parent
            source: card.player?.trackArtUrl ?? ""
            sourceSize.width: 800
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
            retainWhileLoading: true
        }

        MouseArea {
            anchors.fill: parent
            enabled: card.player !== null
            cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
            onClicked: card.clicked()
        }
    }
    // ---------- Cover ----------

    // ---------- Title ----------
    Column {
        id: names
        anchors {
            top: cover.bottom
            topMargin: 14
            left: parent.left
            right: parent.right
            leftMargin: card.padding
            rightMargin: card.padding
        }
        spacing: 3

        SettingsText {
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            elide: Text.ElideRight
            text: card.player ? card.player.trackTitle || "Unknown title" : "Nothing playing"
            font.pixelSize: Theme.fontSizeXL
            font.weight: Font.Bold
        }

        SettingsText {
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            elide: Text.ElideRight
            text: card.player?.trackArtist || " "       // keeps its height
            color: Theme.textMuted
        }
    }
    // ---------- Title ----------

    // ---------- Progress ----------
    Item {
        // ---------- Properties ----------
        id: progress
        anchors {
            top: names.bottom
            topMargin: 6
            left: names.left
            right: names.right
        }
        height: 26
        opacity: time.length > 0 ? 1 : 0.4
        // ---------- Properties ----------

        // ---------- Passed ----------
        SettingsText {
            id: passed
            anchors.verticalCenter: parent.verticalCenter
            text: time.clock(time.position)
            color: Theme.textMuted
            font.pixelSize: Theme.fontSizeSmall
        }
        // ---------- Passed ----------

        // ---------- Track ----------
        Rectangle {
            id: track
            anchors {
                left: passed.right
                right: total.left
                leftMargin: 12
                rightMargin: 12
                verticalCenter: parent.verticalCenter
            }
            height: 6
            radius: Theme.corner(3)
            color: Theme.surfaceHi

            Rectangle {
                width: parent.width * time.level
                height: parent.height
                radius: parent.radius
                color: Theme.accent
            }
        }
        // ---------- Track ----------

        // ---------- Total ----------
        SettingsText {
            id: total
            anchors {
                right: parent.right
                verticalCenter: parent.verticalCenter
            }
            text: time.clock(time.length)
            color: Theme.textMuted
            font.pixelSize: Theme.fontSizeSmall
        }
        // ---------- Total ----------

        // ---------- Seek ----------
        MouseArea {
            anchors {
                left: track.left
                right: track.right
                top: parent.top
                bottom: parent.bottom
            }
            enabled: time.length > 0 && (card.player?.canSeek ?? false)
            cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
            onClicked: event => time.seek(event.x / width * time.length)
        }
        // ---------- Seek ----------
    }
    // ---------- Progress ----------

    // ---------- Playback ----------
    Row {
        id: buttons
        anchors {
            top: progress.bottom
            topMargin: 8
            horizontalCenter: parent.horizontalCenter
        }
        spacing: 10

        SettingsButton {
            glides: true
            anchors.verticalCenter: parent.verticalCenter
            text: "\uf048"
            enabled: card.player?.canGoPrevious ?? false
            onClicked: card.player.previous()
        }

        SettingsButton {
            glides: true
            width: 72
            height: 42
            selected: true
            text: card.player?.isPlaying ? "\uf04c" : "\uf04b"
            enabled: card.player?.canTogglePlaying ?? false
            onClicked: card.player.togglePlaying()
        }

        SettingsButton {
            glides: true
            anchors.verticalCenter: parent.verticalCenter
            text: "\uf051"
            enabled: card.player?.canGoNext ?? false
            onClicked: card.player.next()
        }

        HoverGlide {}
    }
    // ---------- Playback ----------

    // ---------- Lyrics ----------
    DashboardLyrics {
        id: lyrics
        visible: height >= 60
        anchors {
            top: buttons.bottom
            topMargin: 8
            bottom: from.visible ? from.top : parent.bottom
            left: parent.left
            right: parent.right
        }
        wrap: true
        color: "transparent"
        player: card.player
        position: time.position
        onSeekRequested: seconds => time.seek(seconds)
    }
    // ---------- Lyrics ----------

    // ---------- Source of the Lyrics ----------
    SettingsText {
        id: from
        visible: lyrics.source !== ""
        anchors {
            left: parent.left
            bottom: parent.bottom
            leftMargin: card.padding
            bottomMargin: 10
        }
        text: "Lyrics from " + (lyrics.source === "Song file" ? "song file" : lyrics.source)
        color: Theme.textMuted
        font.pixelSize: Theme.fontSizeSmall
    }
    // ---------- Source of the Lyrics ----------
}

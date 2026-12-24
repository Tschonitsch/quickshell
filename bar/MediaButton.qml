// MediaButton.qml
// Current track of the player that is or was playing last. Left click plays
// or pauses, middle is previous, right next.

import QtQuick
import Quickshell.Services.Mpris
import qs.bar.popouts

BarButton {
    id: media
    readonly property int maxLength: 20

    // ---------- Player ----------
    // Stopped players still report their last track, and playerctld only
    // repeats another player.
    readonly property var players: Mpris.players.values.filter(entry =>
        entry.playbackState !== MprisPlaybackState.Stopped && !entry.dbusName.endsWith(".playerctld"))
    readonly property var playing: players.find(entry => entry.isPlaying) ?? null
    // When paused, the one that played last stays instead of any other.
    property var lastPlayer: null
    readonly property var remembered: players.find(entry => entry === lastPlayer) ?? null
    readonly property var player: remembered?.isPlaying ? remembered
        : playing ?? remembered ?? players[0] ?? null
    readonly property string title: player?.trackTitle || player?.identity || ""

    function remember() {
        if (player?.isPlaying)
            lastPlayer = player;
    }

    // Later, because "player" itself depends on the remembered one.
    onPlayerChanged: Qt.callLater(remember)
    onPlayingChanged: Qt.callLater(remember)

    visible: player !== null
    text: (player?.isPlaying ? "\udb80\udf86 " : "\udb80\udfe4 ")
        + (title.length > maxLength ? title.slice(0, maxLength - 1) + "…" : title)

    details: Component {
        MediaPopout { player: media.player }
    }

    onClicked: mouseButton => {
        if (mouseButton === Qt.LeftButton && player.canTogglePlaying)
            player.togglePlaying();
        else if (mouseButton === Qt.MiddleButton && player.canGoPrevious)
            player.previous();
        else if (mouseButton === Qt.RightButton && player.canGoNext)
            player.next();
    }
}

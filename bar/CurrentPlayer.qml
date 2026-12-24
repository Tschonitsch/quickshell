// CurrentPlayer.qml
// Media player that is playing or was playing last.

import QtQuick
import Quickshell
import Quickshell.Services.Mpris

Scope {
    id: root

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

    function remember() {
        if (player?.isPlaying)
            lastPlayer = player;
    }

    // Later, because "player" itself depends on the remembered one.
    onPlayerChanged: Qt.callLater(remember)
    onPlayingChanged: Qt.callLater(remember)
}

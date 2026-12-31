// SongLyrics.qml
// Lyrics of the current song. The search itself is done by lyrics.py. Only
// exists while the media tab is open, so nothing is asked for before.

// ---------- Imports ----------
import QtQuick
import Quickshell
import Quickshell.Io
// ---------- Imports ----------

Scope {
    // ---------- Properties ----------
    id: root
    property var player: null           // MprisPlayer
    // ---------- Properties ----------

    // ---------- Result ----------
    property var lines: []              // { time (seconds), text }
    property string plain               // text without times
    property string source
    property string error
    property bool loading: false
    // ---------- Result ----------

    // ---------- Song ----------
    readonly property bool isMpd: player?.dbusName?.endsWith(".mpd") ?? false
    // Browsers also report videos. Only real songs have an album, so the title
    // of anything else is never sent to the internet.
    readonly property bool isBrowser: /chrom|firefox|zen|brave|vivaldi|edge|opera|plasma-browser/i
        .test(player?.dbusName ?? "")
    readonly property string request: player?.trackTitle ? JSON.stringify({
        title: player.trackTitle,
        artist: player.trackArtist ?? "",
        album: player.trackAlbum ?? "",
        duration: Math.round(player.length ?? 0),
        mpd: isMpd,
        online: !isBrowser || (player.trackAlbum ?? "") !== ""
    }) : ""

    onRequestChanged: {
        lines = [];
        plain = "";
        source = "";
        error = "";
        loading = request !== "";
        // Players change title, artist and length one after the other.
        delay.restart();
    }

    Timer {
        id: delay
        interval: 300
        onTriggered: {
            if (reader.running)
                reader.running = false;     // starts again in onExited
            else
                reader.start();
        }
    }
    // ---------- Song ----------

    // ---------- Search ----------
    Process {
        id: reader
        property string asked

        function start() {
            asked = root.request;
            if (asked !== "")
                running = true;
        }

        command: ["python3", Quickshell.shellPath("bar/popouts/lyrics.py"), asked]
        stdout: StdioCollector {
            onStreamFinished: {
                if (reader.asked !== root.request)
                    return;
                try {
                    const found = JSON.parse(text);
                    root.lines = found.synced;
                    root.plain = found.plain;
                    root.source = found.source;
                    root.error = found.error ?? "";
                } catch (problem) {
                    root.error = "Could not search for lyrics";
                }
                root.loading = false;
            }
        }
        onExited: {
            if (asked !== root.request && !delay.running)
                start();
        }
    }
    // ---------- Search ----------
}

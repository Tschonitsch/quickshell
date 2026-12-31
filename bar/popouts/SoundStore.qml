// SoundStore.qml
// Quiet background sounds, each on or off by itself with its own volume. All are
// off when the shell starts, only the volumes are saved. The recordings are in
// sounds/, see there where they come from.

// ---------- Imports ----------
pragma Singleton

import QtQuick
import QtMultimedia
import Quickshell
import qs.config
// ---------- Imports ----------

Singleton {
    // ---------- Properties ----------
    id: store
    // ---------- Properties ----------

    // ---------- Sounds ----------
    // id is the name of the file, the icon a code of the Nerd Font
    readonly property var sounds: [
        { id: "rain", name: "Rain", icon: 0xF0597 },
        { id: "storm", name: "Thunder", icon: 0xF0593 },
        { id: "wind", name: "Wind", icon: 0xF059D },
        { id: "forest", name: "Forest", icon: 0xF0531 },
        { id: "birds", name: "Birds", icon: 0xF15C6 },
        { id: "stream", name: "Stream", icon: 0xF058C },
        { id: "waves", name: "Waves", icon: 0xF078D },
        { id: "fire", name: "Fire", icon: 0xF0238 },
        { id: "crickets", name: "Crickets", icon: 0xF00E4 }
    ]
    // ---------- Sounds ----------

    // ---------- State ----------
    property var playing: ({})          // id -> true
    readonly property int count: sounds.filter(sound => playing[sound.id]).length

    function level(id) {
        return Config.sounds.volumes[id] ?? 60;
    }

    function setLevel(id, value) {
        Config.sounds.volumes = Object.assign({}, Config.sounds.volumes, { [id]: Math.round(value) });
    }

    function toggle(id) {
        playing = Object.assign({}, playing, { [id]: !playing[id] });
    }

    function stopAll() {
        playing = {};
    }
    // ---------- State ----------

    // ---------- Players ----------
    // A player only exists while its sound is on.
    Instantiator {
        model: store.sounds

        delegate: LazyLoader {
            id: loader
            required property var modelData
            active: !!store.playing[modelData.id]

            MediaPlayer {
                source: "file://" + Quickshell.shellPath("sounds/" + loader.modelData.id + ".ogg")
                loops: MediaPlayer.Infinite
                // Squared, so the slider sounds even over its whole length
                audioOutput: AudioOutput {
                    volume: Math.pow(store.level(loader.modelData.id) / 100, 2)
                }
                Component.onCompleted: play()
                onErrorOccurred: (error, message) => console.warn("Sounds: " + message)
            }
        }
    }
    // ---------- Players ----------
}

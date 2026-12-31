// VolumeButton.qml
// Volume of the default output as a ring, the panel shows the exact value.
// Scrolling changes it, left click opens the audio settings.

// ---------- Imports ----------
import QtQuick
import Quickshell.Services.Pipewire
import qs
import qs.bar.popouts
// ---------- Imports ----------

BarButton {
    // ---------- Properties ----------
    id: volume
    signal settingsRequested()
    readonly property int scrollStep: 2     // percent
    readonly property var sink: Pipewire.defaultAudioSink
    readonly property int percent: Math.round((sink?.audio?.volume ?? 0) * 100)
    readonly property bool isBluetooth: sink?.name.startsWith("bluez_output") ?? false
    readonly property string icon: isBluetooth ? "\uf293"
        : ["\uf026", "\uf027", "\uf028"][Math.min(2, Math.floor(percent / 34))]

    symbol: true
    ringFraction: percent / 100
    status: percent
    color: sink?.audio?.muted ? Theme.textMuted : Theme.accent
    text: sink?.audio?.muted ? "\udb81\udf5f" : icon
    // ---------- Properties ----------

    // ---------- Details ----------
    details: Component {
        VolumePopout { sink: volume.sink }
    }
    // ---------- Details ----------

    // ---------- Pw Object Tracker ----------
    // The volume is only known for tracked nodes.
    PwObjectTracker {
        objects: volume.sink ? [volume.sink] : []
    }
    // ---------- Pw Object Tracker ----------

    // ---------- Handlers ----------
    onClicked: mouseButton => {
        if (mouseButton === Qt.LeftButton)
            settingsRequested();
    }
    onScrolled: steps => {
        if (sink?.audio)
            sink.audio.volume = Math.max(0, Math.min(100, percent + steps * scrollStep)) / 100;
    }
    // ---------- Handlers ----------
}

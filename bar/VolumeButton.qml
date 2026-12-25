// VolumeButton.qml
// Volume of the default output, the panel shows the exact value. Scrolling changes it, left click opens the audio
// settings.

import QtQuick
import Quickshell.Services.Pipewire
import qs
import qs.bar.popouts

BarButton {
    id: volume
    signal settingsRequested()
    readonly property int scrollStep: 2     // percent
    readonly property var sink: Pipewire.defaultAudioSink
    readonly property int percent: Math.round((sink?.audio?.volume ?? 0) * 100)
    readonly property bool isBluetooth: sink?.name.startsWith("bluez_output") ?? false
    readonly property string icon: isBluetooth ? "\uf293"
        : ["\uf026", "\uf027", "\uf028"][Math.min(2, Math.floor(percent / 34))]

    // Constant width, so the bar does not move while scrolling
    textWidth: widest.width
    textAlignment: Text.AlignHCenter
    color: sink?.audio?.muted ? Theme.textMuted : Theme.text
    text: sink?.audio?.muted ? "\udb81\udf5f" : icon

    TextMetrics {
        id: widest
        font.family: Theme.fontBar
        font.pixelSize: volume.pixelSize
        text: "\uf028"
    }

    details: Component {
        VolumePopout { sink: volume.sink }
    }

    // The volume is only known for tracked nodes.
    PwObjectTracker {
        objects: volume.sink ? [volume.sink] : []
    }

    onClicked: mouseButton => {
        if (mouseButton === Qt.LeftButton)
            settingsRequested();
    }
    onScrolled: steps => {
        if (sink?.audio)
            sink.audio.volume = Math.max(0, Math.min(100, percent + steps * scrollStep)) / 100;
    }
}

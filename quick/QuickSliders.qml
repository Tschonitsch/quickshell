// QuickSliders.qml
// Brightness of this monitor and volume, like the sliders at the right edge.

// ---------- Imports ----------
import QtQuick
import Quickshell.Services.Pipewire
import qs
import qs.brightness
import qs.settings.controls
// ---------- Imports ----------

Column {
    // ---------- Properties ----------
    id: sliders
    property string screenName
    readonly property int wheelStep: 2      // percent
    // ---------- Properties ----------

    // ---------- Values ----------
    readonly property var display: BrightnessService.displayFor(screenName)
    readonly property var sink: Pipewire.defaultAudioSink
    readonly property bool muted: sink?.audio?.muted ?? false
    readonly property int volume: sink?.audio ? Math.min(100, Math.round(sink.audio.volume * 100)) : -1

    function setVolume(value) {
        sink.audio.volume = Math.max(0, Math.min(100, value)) / 100;
        sink.audio.muted = false;
    }

    spacing: 10

    // Read again in case it was changed on the monitor itself.
    Component.onCompleted: display?.refresh()

    // The volume is only known for tracked nodes.
    PwObjectTracker {
        objects: sliders.sink ? [sliders.sink] : []
    }
    // ---------- Values ----------

    // ---------- Brightness ----------
    Item {
        visible: sliders.display?.dimmable ?? false
        width: parent.width
        height: brightness.height

        SettingsSlider {
            id: brightness
            value: sliders.display?.percent ?? -1
            onMoved: value => sliders.display.setPercent(value)

            BrightnessIcon {
                anchors.centerIn: parent
                percent: brightness.value
            }
        }

        WheelSteps {
            onStepped: steps => {
                if (brightness.value >= 0)
                    sliders.display.setPercent(brightness.value + steps * sliders.wheelStep);
            }
        }
    }
    // ---------- Brightness ----------

    // ---------- Volume ----------
    Item {
        width: parent.width
        height: volume.height

        SettingsSlider {
            id: volume
            value: sliders.volume
            onMoved: value => sliders.setVolume(value)

            SettingsText {
                anchors.centerIn: parent
                text: sliders.muted ? "\udb81\udf5f" : sliders.volume <= 0 ? "\uf026"
                    : sliders.volume < 50 ? "\uf027" : "\uf028"
                color: Theme.accentText
                font.family: Theme.fontIcon
                font.pixelSize: 18
            }
        }

        WheelSteps {
            onStepped: steps => {
                if (sliders.volume >= 0)
                    sliders.setVolume(sliders.volume + steps * sliders.wheelStep);
            }
        }
    }
    // ---------- Volume ----------
}

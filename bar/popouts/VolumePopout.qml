// VolumePopout.qml
// Output device with a volume slider.

// ---------- Imports ----------
import QtQuick
import qs
import qs.bar.popouts
import qs.settings.controls
// ---------- Imports ----------

PopoutPage {
    // ---------- Properties ----------
    id: page
    property var sink: null
    readonly property bool muted: sink?.audio?.muted ?? false
    readonly property int percent: sink?.audio ? Math.round(sink.audio.volume * 100) : -1

    title: "Volume"
    icon: muted ? "\udb81\udf5f" : "\uf028"
    keepOpen: moving.running
    // ---------- Properties ----------

    // ---------- Moving ----------
    // The mouse may leave the panel while the slider is dragged.
    Timer {
        id: moving
        interval: 600
    }
    // ---------- Moving ----------

    // ---------- Popout Row: Output ----------
    PopoutRow {
        label: "Output"
        value: page.sink?.description || page.sink?.name || "None"
    }
    // ---------- Popout Row: Output ----------

    // ---------- Settings Slider ----------
    SettingsSlider {
        implicitHeight: 32
        value: Math.min(100, page.percent)
        onMoved: value => {
            moving.restart();
            page.sink.audio.volume = value / 100;
            page.sink.audio.muted = false;
        }

        // ---------- Icon ----------
        // Same as on the slider at the screen edge
        Text {
            anchors.centerIn: parent
            text: page.muted ? "\udb81\udf5f" : page.percent <= 0 ? "\uf026"
                : page.percent < 50 ? "\uf027" : "\uf028"
            color: Theme.accentText
            font.family: Theme.fontIcon
            font.pixelSize: 16
        }
        // ---------- Icon ----------
    }
    // ---------- Settings Slider ----------

    // ---------- Mute Button ----------
    SettingsButton {
        text: page.muted ? "Unmute" : "Mute"
        enabled: page.sink?.audio ? true : false
        onClicked: page.sink.audio.muted = !page.muted
    }
    // ---------- Mute Button ----------
}

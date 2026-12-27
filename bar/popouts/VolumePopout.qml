// VolumePopout.qml
// Output device with a volume slider.

import QtQuick
import qs
import qs.bar.popouts
import qs.settings.controls

PopoutPage {
    id: page
    property var sink: null
    readonly property bool muted: sink?.audio?.muted ?? false
    readonly property int percent: sink?.audio ? Math.round(sink.audio.volume * 100) : -1

    title: "Volume"
    icon: muted ? "\udb81\udf5f" : "\uf028"
    keepOpen: moving.running

    // The mouse may leave the panel while the slider is dragged.
    Timer {
        id: moving
        interval: 600
    }

    PopoutRow {
        label: "Output"
        value: page.sink?.description || page.sink?.name || "None"
    }

    SettingsSlider {

        icon: "\udb81\udd7e"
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
    }

    SettingsButton {
        text: page.muted ? "Unmute" : "Mute"
        enabled: page.sink?.audio ? true : false
        onClicked: page.sink.audio.muted = !page.muted
    }
}

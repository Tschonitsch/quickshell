// BrightnessPopup.qml
// Sliders for the brightness of one monitor and the volume. They grow out of the
// frame when the mouse rests at the right screen edge.

import QtQuick
import Quickshell.Services.Pipewire
import Quickshell.Wayland
import qs
import qs.brightness
import qs.frame

EdgeMenu {
    id: root
    readonly property int wheelStep: 2
    // Kept here, so the monitors are already known at the first opening.
    readonly property var display: BrightnessService.displayFor(screenName)

    name: "brightness"
    layer: WlrLayer.Top
    keyboard: false
    closeOnLeave: !(item?.pressed ?? false)
    leaveDelay: 300
    reopenPause: 0

    content: Component {
        Item {
            id: page
            readonly property bool pressed: brightness.pressed || volumeBar.pressed
            readonly property int percent: root.display ? root.display.percent : -1
            readonly property bool dimmable: root.display?.dimmable ?? false

            // Volume of the default output
            readonly property var sink: Pipewire.defaultAudioSink
            readonly property bool muted: sink?.audio?.muted ?? false
            readonly property int volume: sink?.audio ? Math.round(sink.audio.volume * 100) : -1

            implicitWidth: sliders.width + 28
            implicitHeight: sliders.height + 32

            // Read again in case it was changed on the monitor itself.
            Component.onCompleted: {
                if (root.display)
                    root.display.refresh();
            }

            // The volume is only known for tracked nodes.
            PwObjectTracker {
                objects: page.sink ? [page.sink] : []
            }

            // Placed by hand: a Column does not notice a slider that appears
            // before the window is visible.
            Item {
                id: sliders
                anchors.centerIn: parent
                width: volumeBar.width
                height: volumeBar.y + volumeBar.height

                // ---------- Brightness ----------
                EdgeSlider {
                    id: brightness
                    visible: page.dimmable
                    enabled: root.active
                    percent: page.percent
                    wheelStep: root.wheelStep
                    onMoved: value => root.display.setPercent(value)

                    BrightnessIcon {
                        anchors.centerIn: parent
                        percent: page.percent
                    }
                }

                // ---------- Volume ----------
                EdgeSlider {
                    id: volumeBar
                    y: page.dimmable ? brightness.height + 12 : 0
                    enabled: root.active
                    percent: Math.min(100, page.volume)
                    wheelStep: root.wheelStep
                    onMoved: value => {
                        page.sink.audio.volume = Math.max(0, Math.min(100, value)) / 100;
                        page.sink.audio.muted = false;
                    }

                    Text {
                        anchors.centerIn: parent
                        text: page.muted ? "\udb81\udf5f" : page.volume <= 0 ? "\uf026"
                            : page.volume < 50 ? "\uf027" : "\uf028"
                        color: Theme.accentText
                        font.family: Theme.fontIcon
                        font.pixelSize: 18
                    }
                }
            }
        }
    }
}

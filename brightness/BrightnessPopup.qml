// BrightnessPopup.qml
// Hover strip at the right screen edge. When the mouse rests there, sliders for
// the brightness of that monitor and the volume grow out of the frame.

import QtQuick
import Quickshell
import Quickshell.Services.Pipewire
import Quickshell.Wayland
import qs
import qs.brightness
import qs.frame

PanelWindow {
    id: panel
    required property var modelData
    screen: modelData

    // ---------- Options ----------
    readonly property int triggerWidth: Theme.frameWidth
    readonly property int openDelay: 200
    readonly property int closeDelay: 300
    readonly property int wheelStep: 5

    // ---------- State ----------
    readonly property var display: BrightnessService.displayFor(modelData.name)
    readonly property int percent: display ? display.percent : -1
    readonly property bool dimmable: display !== null && display.bus !== ""
    property bool open: false

    // Volume of the default output
    readonly property var sink: Pipewire.defaultAudioSink
    readonly property bool muted: sink?.audio?.muted ?? false
    readonly property int volume: sink?.audio ? Math.round(sink.audio.volume * 100) : -1

    // The volume is only known for tracked nodes.
    PwObjectTracker {
        objects: panel.sink ? [panel.sink] : []
    }

    // ---------- Window ----------
    // Anchored to the right only, which centers it vertically.
    anchors.right: true
    implicitWidth: surface.implicitWidth
    implicitHeight: surface.implicitHeight
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.namespace: "quickshell-brightness"

    // While closed, only the narrow strip accepts mouse input.
    mask: Region {
        item: hoverArea
    }

    // ---------- Open and Close ----------
    readonly property bool keepOpen: hover.hovered || brightness.pressed || volumeBar.pressed

    onKeepOpenChanged: {
        if (keepOpen) {
            closeTimer.stop();
            if (!open)
                openTimer.restart();
        } else {
            openTimer.stop();
            closeTimer.restart();
        }
    }

    Timer {
        id: openTimer
        interval: panel.openDelay
        onTriggered: {
            // Read again in case it was changed on the monitor itself.
            if (panel.display)
                panel.display.refresh();
            panel.open = true;
        }
    }

    Timer {
        id: closeTimer
        interval: panel.closeDelay
        onTriggered: panel.open = false
    }

    // ---------- Hover Area ----------
    Item {
        id: hoverArea
        anchors {
            top: parent.top
            bottom: parent.bottom
            right: parent.right
        }
        width: panel.open ? parent.width : panel.triggerWidth

        HoverHandler {
            id: hover
        }
    }

    // ---------- Popup ----------
    FramePanel {
        id: surface
        anchors.fill: parent
        open: panel.open
        contentWidth: sliders.width + 28
        contentHeight: sliders.height + 32

        // Placed by hand: a Column does not notice a slider that appears while
        // the panel is closed.
        Item {
            id: sliders
            anchors.centerIn: parent
            width: volumeBar.width
            height: volumeBar.y + volumeBar.height

            // ---------- Brightness ----------
            EdgeSlider {
                id: brightness
                visible: panel.dimmable
                enabled: panel.open
                percent: panel.percent
                wheelStep: panel.wheelStep
                onMoved: value => panel.display.setPercent(value)

                BrightnessIcon {
                    anchors.centerIn: parent
                    percent: panel.percent
                }
            }

            // ---------- Volume ----------
            EdgeSlider {
                id: volumeBar
                y: panel.dimmable ? brightness.height + 12 : 0
                enabled: panel.open
                percent: Math.min(100, panel.volume)
                wheelStep: panel.wheelStep
                onMoved: value => {
                    panel.sink.audio.volume = Math.max(0, Math.min(100, value)) / 100;
                    panel.sink.audio.muted = false;
                }

                Text {
                    anchors.centerIn: parent
                    text: panel.muted ? "\udb81\udf5f" : panel.volume <= 0 ? "\uf026"
                        : panel.volume < 50 ? "\uf027" : "\uf028"
                    color: Theme.accentText
                    font.family: Theme.fontIcon
                    font.pixelSize: 18
                }
            }
        }
    }
}

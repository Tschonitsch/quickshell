// ClockGroup.qml
// Large time exactly in the middle of the bar, on the same background as the
// other groups. Right of it weekday and date. Only while microphone, camera or
// screen are in use the background grows to the left and shows them. A panel
// opens below the time.

// ---------- Imports ----------
import QtQuick
import Quickshell
import qs
import qs.config
// ---------- Imports ----------

BarButton {
    // ---------- Properties ----------
    id: group
    textWidth: useWidth + time.implicitWidth + gap + date.implicitWidth
    padding: 16

    readonly property int gap: 12
    // Room left of the time, none while nothing is in use
    property real useWidth: capture.implicitWidth > 0 ? Math.ceil(capture.implicitWidth) + gap : 0
    // Where the time has its middle, the bar and the panel are centered on it.
    readonly property real panelCenter: padding + useWidth + time.implicitWidth / 2
    readonly property var names: Qt.locale("en_US")

    readonly property bool hovered: popouts?.source === group && popouts.sourceHovered
    // ---------- Properties ----------

    // ---------- Clock ----------
    Behavior on useWidth {
        NumberAnimation { duration: 220; easing.type: Easing.OutCubic }
    }
    // ---------- Clock ----------

    // ---------- Clock ----------
    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }
    // ---------- Clock ----------

    // ---------- Bar Pill ----------
    BarPill {
        anchors.verticalCenter: parent.verticalCenter
        width: parent.width
        z: -1
    }
    // ---------- Bar Pill ----------

    // ---------- Time ----------
    BarText {
        id: time
        x: group.padding + group.useWidth
        anchors.verticalCenter: parent.verticalCenter
        text: TimeText.time(clock.date)
        color: Theme.text
        opacity: group.hovered ? 0.75 : 1
        renderType: Text.NativeRendering
        font.pixelSize: Theme.fontSizeNormal * 2
        font.weight: Font.ExtraBold
    }
    // ---------- Time ----------

    // ---------- In Use ----------
    // Hides the icons until the background has made room for them
    Item {
        x: group.padding
        width: Math.max(0, group.useWidth - group.gap)
        height: parent.height
        clip: true

        CaptureIndicator {
            id: capture
            anchors.right: parent.right
            width: implicitWidth
            height: parent.height
        }
    }
    // ---------- In Use ----------

    // ---------- Date ----------
    Row {
        id: date
        anchors {
            left: time.right
            leftMargin: group.gap
            verticalCenter: parent.verticalCenter
        }
        spacing: group.gap

        Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            width: 1
            height: 18
            color: Theme.textMuted
            opacity: 0.5
        }

        Column {
            anchors.verticalCenter: parent.verticalCenter

            Repeater {
                model: ["ddd", "d MMM"]

                BarText {
                    required property string modelData
                    height: 12
                    text: clock.date.toLocaleDateString(group.names, modelData)
                    color: Theme.textMuted
                    renderType: Text.NativeRendering
                    font.pixelSize: Theme.fontSizeBadge
                    font.weight: Font.DemiBold
                    font.capitalization: Font.AllUppercase
                }
            }
        }
    }
    // ---------- Date ----------
}

// ClockGroup.qml
// Time exactly in the middle of the bar, the weekday on its left and the date on
// its right. The handle below shows that a panel opens here: it gets longer under
// the mouse and disappears into the panel.

import QtQuick
import Quickshell
import qs
import qs.config

BarButton {
    id: group
    textWidth: 2 * (sideWidth + gap) + time.implicitWidth
    padding: 14

    readonly property int gap: 14
    // The same on both sides, so the time stays in the middle.
    readonly property real sideWidth: Math.ceil(Math.max(weekday.implicitWidth, day.implicitWidth))
    readonly property var names: Qt.locale("en_US")

    readonly property bool active: popouts?.source === group
    readonly property bool hovered: active && popouts.sourceHovered
    readonly property bool opened: active && popouts.open

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    // ---------- Time ----------
    BarText {
        id: time
        anchors.centerIn: parent
        anchors.verticalCenterOffset: -3        // room for the handle
        text: TimeText.time(clock.date)
        color: Theme.text
        renderType: Text.NativeRendering
        font.pixelSize: Theme.fontSizeNormal + 3
        font.weight: Font.Bold
    }

    // ---------- Date ----------
    BarText {
        id: weekday
        anchors {
            right: time.left
            rightMargin: group.gap
            baseline: time.baseline
        }
        text: clock.date.toLocaleDateString(group.names, "dddd")
        color: Theme.textMuted
        renderType: Text.NativeRendering
        font.pixelSize: Theme.fontSizeNormal
    }

    BarText {
        id: day
        anchors {
            left: time.right
            leftMargin: group.gap
            baseline: time.baseline
        }
        text: clock.date.toLocaleDateString(group.names, "d MMM")
        color: Theme.textMuted
        renderType: Text.NativeRendering
        font.pixelSize: Theme.fontSizeNormal
    }

    // ---------- Handle ----------
    Rectangle {
        anchors {
            horizontalCenter: parent.horizontalCenter
            bottom: parent.bottom
            bottomMargin: 6
        }
        width: group.opened ? 130 : group.hovered ? 46 : 28
        height: 3
        radius: Theme.corner(height / 2)
        color: Theme.accent
        opacity: group.opened ? 0 : 1

        Behavior on width {
            NumberAnimation { duration: 240; easing.type: Easing.OutCubic }
        }
        Behavior on opacity {
            NumberAnimation { duration: 200 }
        }
    }
}

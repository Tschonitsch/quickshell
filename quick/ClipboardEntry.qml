// ClipboardEntry.qml
// One copied text in QuickClipboard. Gets lighter under the mouse,
// a click copies it again, the x removes it. The content is set inside.

// ---------- Imports ----------
import QtQuick
import qs
import qs.quick
import qs.settings.controls
// ---------- Imports ----------

Rectangle {
    // ---------- Properties ----------
    id: entry
    required property string value
    property color base: "transparent"
    // The x sits in the upper right corner instead of the middle of the side.
    property bool cornerRemove: false
    readonly property bool current: value === ClipboardStore.current
    signal copied()
    // ---------- Properties ----------

    // ---------- What it is ----------
    readonly property string line: value.slice(0, 300).trim().replace(/\s+/g, " ")
    readonly property var swatch: ClipboardStore.swatch(value)
    readonly property string kind: ClipboardStore.kind(value)
    readonly property string icon:
        ({ Link: "\uf0c1", Color: "\uf53f", Path: "\uf07b", Text: "\uf15c" })[kind]

    radius: Theme.corner(14)
    color: hover.hovered ? Theme.hovered(base.a > 0 ? base : Theme.surface) : base

    HoverHandler {
        id: hover
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: {
            ClipboardStore.copy(entry.value);
            entry.copied();
        }
    }
    // ---------- What it is ----------

    // ---------- Remove ----------
    Rectangle {
        z: 1
        visible: hover.hovered
        anchors {
            right: parent.right
            rightMargin: 6
            top: entry.cornerRemove ? parent.top : undefined
            topMargin: 6
            verticalCenter: entry.cornerRemove ? undefined : parent.verticalCenter
        }
        width: 22
        height: 22
        radius: Theme.corner(11)
        color: Theme.bg

        SettingsText {
            anchors.centerIn: parent
            text: "\uf00d"
            color: Theme.textMuted
            font.family: Theme.fontIcon
            font.pixelSize: Theme.fontSizeSmall
        }

        MouseArea {
            anchors.fill: parent
            anchors.margins: -4
            cursorShape: Qt.PointingHandCursor
            onClicked: ClipboardStore.remove(entry.value)
        }
    }
    // ---------- Remove ----------
}

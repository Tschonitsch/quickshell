// DashboardLyrics.qml
// Lyrics with the line being sung in the middle, by default with one line above
// and one below. A click on a line jumps there.

// ---------- Imports ----------
import QtQuick
import qs
import qs.bar.popouts
import qs.settings.controls
// ---------- Imports ----------

Rectangle {
    // ---------- Properties ----------
    id: root
    property var player: null           // MprisPlayer
    property real position: 0           // seconds
    signal seekRequested(real seconds)
    property bool wrap: false           // long lines take several rows
    readonly property alias source: lyrics.source   // where they were found
    readonly property int lineHeight: 30

    // Index of the line being sung, -1 before the first one
    readonly property int current: {
        let index = -1;
        while (index + 1 < lyrics.lines.length && lyrics.lines[index + 1].time <= position + 0.2)
            index++;
        return index;
    }

    implicitHeight: 3 * lineHeight + 24
    radius: Theme.corner(24)
    color: Theme.surface
    // ---------- Properties ----------

    // ---------- Lyrics ----------
    SongLyrics {
        id: lyrics
        player: root.player
    }
    // ---------- Lyrics ----------

    // ---------- View ----------
    Item {
        // ---------- Properties ----------
        id: view
        anchors {
            fill: parent
            margins: 12
            leftMargin: 24
            rightMargin: 24
        }
        clip: true
        // ---------- Properties ----------

        // ---------- With Times ----------
        Column {
            readonly property Item target: lyrics.lines.length > 0 && lineItems.count > 0
                ? lineItems.itemAt(Math.max(0, root.current)) : null
            // Before the first line that one waits below the middle.
            y: target ? (view.height - target.height) / 2 - target.y + (root.current < 0 ? root.lineHeight : 0) : 0
            width: parent.width

            Behavior on y {
                NumberAnimation { duration: 350; easing.type: Easing.OutCubic }
            }

            Repeater {
                id: lineItems
                model: lyrics.lines

                SettingsText {
                    id: line
                    required property var modelData
                    required property int index
                    readonly property bool sung: index === root.current
                    width: view.width
                    height: root.wrap ? Math.max(root.lineHeight, implicitHeight + 8) : root.lineHeight
                    wrapMode: root.wrap ? Text.Wrap : Text.NoWrap
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                    elide: Text.ElideRight
                    text: modelData.text || "\u266a"
                    color: sung ? Theme.accent : lineMouse.containsMouse ? Theme.text : Theme.textMuted
                    font.pixelSize: Theme.fontSizeLarge
                    font.weight: sung ? Font.Bold : Font.Normal

                    Behavior on color {
                        ColorAnimation { duration: Theme.animMed }
                    }

                    MouseArea {
                        id: lineMouse
                        anchors.fill: parent
                        enabled: root.player?.canSeek ?? false
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.seekRequested(line.modelData.time)
                    }
                }
            }
        }
        // ---------- With Times ----------

        // ---------- Without Times ----------
        // Cannot follow the song, so it is scrolled with the mouse wheel.
        Flickable {
            visible: lyrics.lines.length === 0 && lyrics.plain !== ""
            anchors.fill: parent
            boundsBehavior: Flickable.StopAtBounds
            contentHeight: plainText.height

            SettingsText {
                id: plainText
                width: parent.width
                wrapMode: Text.Wrap
                horizontalAlignment: Text.AlignHCenter
                lineHeightMode: Text.FixedHeight
                lineHeight: root.lineHeight
                text: lyrics.plain
            }
        }
        // ---------- Without Times ----------

        // ---------- Nothing ----------
        SettingsText {
            visible: lyrics.lines.length === 0 && lyrics.plain === ""
            anchors.centerIn: parent
            text: !root.player ? "Lyrics appear here" : lyrics.loading ? "Searching lyrics…"
                : lyrics.error || "No lyrics found"
            color: Theme.textMuted
        }
        // ---------- Nothing ----------
    }
    // ---------- View ----------
}

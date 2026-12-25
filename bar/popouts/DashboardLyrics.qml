// DashboardLyrics.qml
// Three lines of the lyrics: the one being sung in the middle, the one before
// above and the next one below. A click on a line jumps there.

import QtQuick
import qs
import qs.bar.popouts
import qs.settings.controls

Rectangle {
    id: root
    property var player: null           // MprisPlayer
    property real position: 0           // seconds
    signal seekRequested(real seconds)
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

    SongLyrics {
        id: lyrics
        player: root.player
    }

    Item {
        id: view
        anchors {
            fill: parent
            margins: 12
            leftMargin: 24
            rightMargin: 24
        }
        clip: true

        // ---------- With Times ----------
        Column {
            y: (1 - root.current) * root.lineHeight
            width: parent.width

            Behavior on y {
                NumberAnimation { duration: 350; easing.type: Easing.OutCubic }
            }

            Repeater {
                model: lyrics.lines

                SettingsText {
                    id: line
                    required property var modelData
                    required property int index
                    readonly property bool sung: index === root.current
                    width: view.width
                    height: root.lineHeight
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

        // ---------- Nothing ----------
        SettingsText {
            visible: lyrics.lines.length === 0 && lyrics.plain === ""
            anchors.centerIn: parent
            text: !root.player ? "Lyrics appear here" : lyrics.loading ? "Searching lyrics…"
                : lyrics.error || "No lyrics found"
            color: Theme.textMuted
        }
    }
}

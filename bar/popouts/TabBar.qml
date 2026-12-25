// TabBar.qml
// Tabs with an icon above the name, all equally wide over the whole width. The
// line below them moves to the selected one.

import QtQuick
import qs
import qs.bar

Item {
    id: bar
    property var tabs: []               // names
    property var icons: []
    property var counts: []             // optional number behind each name
    property int tab: 0                 // index of the selected one
    property bool animated: true        // not while it is being built
    signal selected(string name)
    readonly property real cellWidth: width / tabs.length
    height: 58

    Row {
        id: labels

        Repeater {
            id: buttons
            model: bar.tabs

            Item {
                id: button
                required property string modelData
                required property int index
                readonly property color ink: bar.tab === index ? Theme.accent
                    : mouse.containsMouse ? Theme.text : Theme.textMuted
                // Of the line below it
                readonly property real nameWidth: label.implicitWidth
                width: bar.cellWidth
                height: bar.height

                // ---------- Hover ----------
                Rectangle {
                    anchors.centerIn: names
                    width: names.width + 48
                    height: names.height + 8
                    radius: Theme.corner(16)
                    color: Theme.surfaceHi
                    opacity: mouse.containsMouse && bar.tab !== button.index ? 0.6 : 0

                    Behavior on opacity {
                        NumberAnimation { duration: Theme.animMed }
                    }
                }

                Column {
                    id: names
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: 2
                    spacing: 2

                    BarText {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: bar.icons[button.index]
                        color: button.ink
                        font.pixelSize: 20

                        Behavior on color {
                            ColorAnimation { duration: Theme.animMed }
                        }
                    }

                    BarText {
                        id: label
                        text: button.modelData + (bar.counts[button.index] ? " " + bar.counts[button.index] : "")
                        color: button.ink
                        font.family: Theme.fontMono
                        font.pixelSize: Theme.fontSizeNormal
                        font.weight: Font.DemiBold

                        Behavior on color {
                            ColorAnimation { duration: Theme.animMed }
                        }
                    }
                }

                MouseArea {
                    id: mouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: bar.selected(button.modelData)
                }
            }
        }
    }

    // ---------- Separator ----------
    Rectangle {
        anchors.bottom: parent.bottom
        width: parent.width
        height: 1
        color: Theme.surfaceHi
    }

    // ---------- Selected Tab ----------
    // Moves like the line of the workspaces: one end runs ahead and the
    // other follows, so it stretches.
    Rectangle {
        readonly property Item target: buttons.count > bar.tab ? buttons.itemAt(bar.tab) : null
        readonly property real start: target ? target.x + (target.width - target.nameWidth) / 2 - 4 : 0
        property real head: start
        property real tail: start
        property real length: (target?.nameWidth ?? 0) + 8

        x: Math.min(head, tail)
        anchors.bottom: parent.bottom
        width: Math.abs(head - tail) + length
        height: 3
        topLeftRadius: Theme.corner(3)
        topRightRadius: Theme.corner(3)
        color: Theme.accent

        Behavior on head {
            enabled: bar.animated
            NumberAnimation { duration: 160; easing.type: Easing.OutCubic }
        }
        Behavior on tail {
            enabled: bar.animated
            NumberAnimation { duration: 420; easing.type: Easing.OutCubic }
        }
        Behavior on length {
            enabled: bar.animated
            NumberAnimation { duration: 260; easing.type: Easing.OutCubic }
        }
    }
}

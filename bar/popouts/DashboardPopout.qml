// DashboardPopout.qml
// Dashboard below the clock with two tabs: the media player with lyrics and
// weather, and the load of the computer. Only the visible tab exists, so nothing
// is measured or searched while it is not shown. Switching moves the line below
// the tabs like the one of the workspaces and slides the content a little.

import QtQuick
import qs
import qs.bar
import qs.bar.popouts
import qs.config

Column {
    id: page
    property var player: null           // MprisPlayer
    property var players: []            // all that can be picked
    readonly property var tabs: ["Media", "Performance"]
    readonly property var icons: ["\udb81\udf5a", "\udb81\udcc5"]      // note, speedometer
    // Saved, so it opens where it was left. Unknown names show the first one.
    readonly property int tab: Math.max(0, tabs.indexOf(Config.bar.dashboardTab))
    signal pageRequested(string page)     // title of a settings page
    signal closeRequested()

    // ---------- Switch ----------
    property int shown: -1              // tab in the loader, follows "tab"
    property int direction: 0           // 1: to a tab further right
    property bool animated: false       // not while the panel is being built

    function select(name) {
        animated = true;
        Config.bar.dashboardTab = name;
    }

    onTabChanged: {
        if (shown < 0)
            return;
        direction = Math.sign(tab - shown);
        change.restart();
    }
    Component.onCompleted: shown = tab

    function openPlayer() {
        PlayerWindow.open(player);
        closeRequested();
    }

    width: 780
    spacing: 14

    // ---------- Tabs ----------
    // Icon above the name, all equally wide over the whole width
    Item {
        id: bar
        readonly property real cellWidth: width / page.tabs.length
        width: parent.width
        height: 58

        Row {
            id: labels

            Repeater {
                id: buttons
                model: page.tabs

                Item {
                    id: button
                    required property string modelData
                    required property int index
                    readonly property color ink: page.tab === index ? Theme.accent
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
                        opacity: mouse.containsMouse && page.tab !== button.index ? 0.6 : 0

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
                            text: page.icons[button.index]
                            color: button.ink
                            font.pixelSize: 20

                            Behavior on color {
                                ColorAnimation { duration: Theme.animMed }
                            }
                        }

                        BarText {
                            id: label
                            text: button.modelData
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
                        onClicked: page.select(button.modelData)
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
            readonly property Item target: buttons.count > page.tab ? buttons.itemAt(page.tab) : null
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
                enabled: page.animated
                NumberAnimation { duration: 160; easing.type: Easing.OutCubic }
            }
            Behavior on tail {
                enabled: page.animated
                NumberAnimation { duration: 420; easing.type: Easing.OutCubic }
            }
            Behavior on length {
                enabled: page.animated
                NumberAnimation { duration: 260; easing.type: Easing.OutCubic }
            }
        }
    }

    // ---------- Content ----------
    Loader {
        id: content
        width: parent.width
        height: 440                     // same for all, so nothing jumps
        sourceComponent: [media, performance][page.shown] ?? null
        transform: Translate { id: slide }
    }

    // The old page leaves a little to one side, the new one comes from the
    // other. In between nothing is visible, so loading it does not show.
    SequentialAnimation {
        id: change

        ParallelAnimation {
            NumberAnimation { target: content; property: "opacity"; to: 0; duration: 100 }
            NumberAnimation {
                target: slide
                property: "x"
                to: -24 * page.direction
                duration: 100
                easing.type: Easing.InCubic
            }
        }
        ScriptAction { script: page.shown = page.tab }
        ParallelAnimation {
            NumberAnimation { target: content; property: "opacity"; to: 1; duration: 200 }
            NumberAnimation {
                target: slide
                property: "x"
                from: 24 * page.direction
                to: 0
                duration: 260
                easing.type: Easing.OutCubic
            }
        }
    }

    Component {
        id: media
        DashboardMedia {
            player: page.player
            players: page.players
            onPlayerRequested: page.openPlayer()
            onPageRequested: title => page.pageRequested(title)
        }
    }

    Component {
        id: performance
        DashboardPerformance {
            onPageRequested: title => page.pageRequested(title)
        }
    }
}

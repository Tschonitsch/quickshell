// DashboardPopout.qml
// Dashboard below the workspaces with three tabs: an overview of the day, the
// media player with lyrics and the load of the computer. Only the visible tab
// exists, so nothing is measured or searched while it is not shown. Switching
// moves the marked button like the workspaces and slides the content a little.

import QtQuick
import qs
import qs.bar
import qs.bar.popouts
import qs.config

Column {
    id: page
    property var player: null           // MprisPlayer
    readonly property var tabs: ["Overview", "Music", "Performance"]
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
    Item {
        anchors.horizontalCenter: parent.horizontalCenter
        width: labels.width
        height: 32

        // ---------- Buttons ----------
        Repeater {
            model: buttons.count

            Rectangle {
                required property int index
                readonly property Item label: buttons.itemAt(index)
                x: label?.x ?? 0
                width: label?.width ?? 0
                height: 32
                radius: Theme.corner(height / 2)
                color: Theme.surfaceHi
            }
        }

        // ---------- Selected Tab ----------
        // Moves like the line of the workspaces: one end runs ahead and the
        // other follows, so it stretches.
        Rectangle {
            readonly property Item target: buttons.count > page.tab ? buttons.itemAt(page.tab) : null
            property real head: target?.x ?? 0
            property real tail: target?.x ?? 0
            property real length: target?.width ?? 0

            x: Math.min(head, tail)
            width: Math.abs(head - tail) + length
            height: 32
            radius: Theme.corner(height / 2)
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

        // ---------- Labels ----------
        Row {
            id: labels
            spacing: 6

            Repeater {
                id: buttons
                model: page.tabs

                Item {
                    id: button
                    required property string modelData
                    required property int index
                    width: label.implicitWidth + 28
                    height: 32

                    BarText {
                        id: label
                        anchors.centerIn: parent
                        text: button.modelData
                        color: page.tab === button.index ? Theme.accentText
                            : mouse.containsMouse ? Theme.accent : Theme.text
                        font.family: Theme.fontMono
                        font.pixelSize: Theme.fontSizeSmall
                        font.weight: Font.DemiBold

                        Behavior on color {
                            ColorAnimation { duration: Theme.animMed }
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
    }

    // ---------- Content ----------
    Loader {
        id: content
        width: parent.width
        height: 350                     // same for all, so nothing jumps
        sourceComponent: [overview, music, performance][page.shown] ?? null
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
        id: overview
        DashboardOverview {
            player: page.player
            onPlayerRequested: page.openPlayer()
            onPageRequested: title => page.pageRequested(title)
        }
    }

    Component {
        id: music
        DashboardMusic {
            player: page.player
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

// DashboardPopout.qml
// Dashboard below the workspaces with three tabs: an overview of the day, the
// media player with lyrics and the load of the computer. Only the visible tab
// exists, so nothing is measured or searched while it is not shown.

import QtQuick
import qs
import qs.bar.popouts
import qs.config
import qs.settings.controls

Column {
    id: page
    property var player: null           // MprisPlayer
    readonly property var tabs: ["Overview", "Music", "Performance"]
    // Saved, so it opens where it was left. Unknown names show the first one.
    readonly property int tab: Math.max(0, tabs.indexOf(Config.bar.dashboardTab))
    signal pageRequested(string page)     // title of a settings page
    signal closeRequested()

    function openPlayer() {
        PlayerWindow.open(player);
        closeRequested();
    }

    width: 780
    spacing: 14

    // ---------- Tabs ----------
    Row {
        anchors.horizontalCenter: parent.horizontalCenter
        spacing: 6

        Repeater {
            model: page.tabs

            SettingsButton {
                required property string modelData
                required property int index
                text: modelData
                selected: page.tab === index
                onClicked: Config.bar.dashboardTab = modelData
            }
        }
    }

    // ---------- Content ----------
    Loader {
        width: parent.width
        height: 350                     // same for all, so nothing jumps
        sourceComponent: [overview, music, performance][page.tab]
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

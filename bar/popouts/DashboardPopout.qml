// DashboardPopout.qml
// Dashboard below the workspaces with three tabs: an overview of the day, the
// media player with lyrics and the load of the computer. Only the visible tab
// exists, so nothing is measured or searched while it is not shown.

import QtQuick
import qs
import qs.bar.popouts
import qs.settings.controls

Column {
    id: page
    property var player: null           // MprisPlayer
    property int tab: 0
    signal pageRequested(string page)     // title of a settings page

    width: 780
    spacing: 14

    // ---------- Tabs ----------
    Row {
        anchors.horizontalCenter: parent.horizontalCenter
        spacing: 6

        Repeater {
            model: ["Overview", "Music", "Performance"]

            SettingsButton {
                required property string modelData
                required property int index
                text: modelData
                selected: page.tab === index
                onClicked: page.tab = index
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
            onPageRequested: title => page.pageRequested(title)
        }
    }

    Component {
        id: music
        DashboardMusic {
            player: page.player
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

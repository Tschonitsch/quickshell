// DashboardPopout.qml
// Dashboard below the clock with two tabs: how long each program was used
// today, and the own activity on GitHub. Only the visible tab exists, so nothing
// is measured or searched while it is not shown. Switching moves the line below
// the tabs like the one of the workspaces and slides the content a little.

import QtQuick
import qs
import qs.bar
import qs.bar.popouts
import qs.config

Column {
    id: page
    readonly property var tabs: ["Screen time", "GitHub"]
    readonly property var icons: ["\uf017", "\uf09b"]      // clock, GitHub
    // Saved, so it opens where it was left. Unknown names show the first one.
    readonly property int tab: Math.max(0, tabs.indexOf(Config.bar.dashboardTab))
    signal pageRequested(string page)     // title of a settings page
    signal closeRequested()
    readonly property bool usesTab: true    // the bar gives it the keyboard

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

    width: 780
    spacing: 14

    // ---------- Tabs ----------
    TabBar {
        width: parent.width
        tabs: page.tabs
        icons: page.icons
        tab: page.tab
        animated: page.animated
        onSelected: name => page.select(name)
    }

    // ---------- Content ----------
    Loader {
        id: content
        width: parent.width
        height: 440                     // same for all, so nothing jumps
        sourceComponent: [time, github][page.shown] ?? null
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
        id: time
        Loader {
            source: Config.bar.rings ? "DashboardTime.qml" : "DashboardTimePlain.qml"
            onLoaded: {
                item.opened.connect(page.closeRequested);
                item.settingsRequested.connect(() => page.pageRequested("Screen Time"));
            }
        }
    }

    Component {
        id: github
        DashboardGitHub {
            onOpened: page.closeRequested()
        }
    }
}

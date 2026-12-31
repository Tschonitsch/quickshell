// WindowsPopout.qml
// Open windows of one monitor, or of all of them (setting "Windows of all
// monitors"), and the system tray, one below the other. Left click focuses a
// window or opens a tray program, middle click closes a window, right click
// unfolds the menu below the line.

// ---------- Imports ----------
import QtQuick
import Quickshell
import Quickshell.Services.SystemTray
import Quickshell.Wayland
import qs
import qs.bar
import qs.config
import qs.launcher
// ---------- Imports ----------

Flickable {
    // ---------- Properties ----------
    id: page
    required property ShellScreen screen
    property var current: null          // window named in the bar
    property var unfolded: null         // window or tray item with its menu open
    property int maxHeight: 580         // then it scrolls
    signal done()       // something was chosen

    readonly property var windows: ToplevelManager.toplevels.values
        .filter(window => Config.bar.allWindows || window.screens.includes(page.screen))
    readonly property int trayCount: SystemTray.items.values.length

    implicitWidth: Theme.leftPanelWidth
    implicitHeight: Math.min(list.implicitHeight, maxHeight)
    contentHeight: list.implicitHeight
    interactive: contentHeight > height
    boundsBehavior: Flickable.StopAtBounds
    clip: true
    // ---------- Properties ----------

    // ---------- Unfold ----------
    function unfold(target) {
        unfolded = unfolded === target ? null : target;
    }
    // ---------- Unfold ----------

    // ---------- List ----------
    Column {
        // ---------- Properties ----------
        id: list
        width: page.width
        spacing: 2
        // ---------- Properties ----------

        // ---------- Windows ----------
        Heading {
            text: page.windows.length > 0 ? "Windows" : "No windows"
        }

        Repeater {
            model: ScriptModel {
                values: page.windows
            }

            Column {
                id: row
                required property var modelData
                readonly property string appId: modelData.appId
                // The list is mentioned, so it is looked up again once it is loaded.
                readonly property var app: DesktopEntries.applications.values.length > 0
                    ? DesktopEntries.heuristicLookup(appId) : null
                readonly property string shortId: appId.split(".").pop()
                width: list.width
                spacing: 2

                Line {
                    label: row.app?.name || row.shortId.charAt(0).toUpperCase() + row.shortId.slice(1)
                    icon: IconIndex.source(row.app?.icon || row.appId)
                        || Quickshell.iconPath("application-x-executable", true)
                    active: row.modelData === page.current
                    open: page.unfolded === row.modelData
                    onClicked: button => {
                        if (button === Qt.RightButton) {
                            page.unfold(row.modelData);
                        } else if (button === Qt.MiddleButton) {
                            row.modelData.close();
                        } else {
                            row.modelData.activate();
                            page.done();
                        }
                    }
                }

                Loader {
                    active: page.unfolded === row.modelData
                    visible: active
                    sourceComponent: Fold {
                        AppActions {
                            width: parent.width
                            window: row.modelData
                            onDone: page.done()
                        }
                    }
                }
            }
        }
        // ---------- Windows ----------

        // ---------- Tray ----------
        Item {
            visible: page.trayCount > 0
            width: list.width
            height: 17

            Rectangle {
                anchors.centerIn: parent
                width: parent.width
                height: 1
                color: Theme.border
            }
        }

        Heading {
            visible: page.trayCount > 0
            text: "Tray"
        }

        Repeater {
            model: SystemTray.items

            Column {
                id: tray
                required property var modelData
                width: list.width
                spacing: 2

                Line {
                    label: tray.modelData.title || tray.modelData.tooltipTitle || tray.modelData.id
                    icon: tray.modelData.icon
                    open: page.unfolded === tray.modelData
                    onClicked: button => {
                        if (button === Qt.MiddleButton) {
                            tray.modelData.secondaryActivate();
                        } else if (button === Qt.LeftButton && !tray.modelData.onlyMenu) {
                            tray.modelData.activate();
                            page.done();
                        } else if (tray.modelData.hasMenu) {
                            page.unfold(tray.modelData);
                        }
                    }
                }

                Loader {
                    active: page.unfolded === tray.modelData && tray.modelData.hasMenu
                    visible: active
                    sourceComponent: Fold {
                        TrayActions {
                            width: parent.width
                            handle: tray.modelData.menu
                            onDone: page.done()
                        }
                    }
                }
            }
        }
        // ---------- Tray ----------
    }
    // ---------- List ----------

    // ---------- Heading ----------
    component Heading: BarText {
        height: 24
        color: Theme.textMuted
        font.pixelSize: Theme.fontSizeSmall
    }
    // ---------- Heading ----------

    // ---------- Line ----------
    // One window or tray program
    component Line: Rectangle {
        id: line
        property string label
        property string icon
        property bool active: false
        property bool open: false
        signal clicked(int button)

        width: list.width
        height: 36
        radius: Theme.corner(14)
        color: open || mouse.containsMouse ? Theme.surfaceHi : active ? Theme.surface : "transparent"

        TintedIcon {
            x: 10
            anchors.verticalCenter: parent.verticalCenter
            source: line.icon
        }

        BarText {
            x: 40
            width: parent.width - x - 12
            height: parent.height
            elide: Text.ElideRight
            text: line.label
            color: Theme.text
            renderType: Text.NativeRendering
            font.pixelSize: Theme.fontSizeNormal
        }

        MouseArea {
            id: mouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
            onClicked: event => line.clicked(event.button)
        }
    }
    // ---------- Line ----------

    // ---------- Fold ----------
    // The unfolded menu, indented below its line
    component Fold: Rectangle {
        default property alias content: inner.data
        width: list.width
        height: inner.height + 12
        radius: Theme.corner(14)
        color: Theme.surface

        Column {
            id: inner
            x: 28
            y: 6
            width: parent.width - 36
        }
    }
    // ---------- Fold ----------
}

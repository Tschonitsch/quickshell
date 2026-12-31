// WorkspacePopout.qml
// Small live picture of a workspace: its windows at their places on the
// wallpaper. Also works for workspaces that are not on screen.

// ---------- Imports ----------
import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Widgets
import qs
import qs.launcher
import qs.settings.controls
// ---------- Imports ----------

Column {
    // ---------- Properties ----------
    id: page
    property var workspace: null        // HyprlandWorkspace
    required property ShellScreen screen
    signal clicked()
    width: Theme.leftPanelWidth
    spacing: 10

    readonly property real factor: width / screen.width
    readonly property int count: workspace?.toplevels.values.length ?? 0
    property string wallpaper: ""
    property color backdrop: Theme.surface      // when a plain color is set instead
    // ---------- Properties ----------

    // ---------- On Workspace Changed ----------
    // Places and sizes are only as new as the last request.
    onWorkspaceChanged: Hyprland.refreshToplevels()
    // ---------- On Workspace Changed ----------

    // ---------- Refresh Timer ----------
    Timer {
        interval: 400
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: Hyprland.refreshToplevels()
    }
    // ---------- Refresh Timer ----------

    // ---------- Wallpaper Query ----------
    Process {
        running: true
        command: ["awww", "query"]
        stdout: StdioCollector {
            onStreamFinished: {
                page.wallpaper = text.match(/displaying: image: (.+)$/m)?.[1] ?? "";
                const plain = text.match(/displaying: color: ([0-9a-f]{6})/i)?.[1];
                if (plain)
                    page.backdrop = "#" + plain;
            }
        }
    }
    // ---------- Wallpaper Query ----------

    // ---------- Title ----------
    Item {
        width: parent.width
        height: title.height

        SettingsText {
            id: title
            text: "Workspace " + (page.workspace?.id ?? "")
            font.bold: true
        }

        SettingsText {
            anchors.right: parent.right
            text: page.count === 0 ? "Empty" : page.count === 1 ? "1 window" : page.count + " windows"
            color: Theme.textMuted
            font.pixelSize: Theme.fontSizeSmall
        }
    }
    // ---------- Title ----------

    // ---------- Picture ----------
    ClippingRectangle {
        // ---------- Properties ----------
        width: parent.width
        height: Math.round(page.screen.height * page.factor)
        radius: Theme.corner(12)
        color: page.backdrop
        // ---------- Properties ----------

        // ---------- Image ----------
        Image {
            anchors.fill: parent
            source: page.wallpaper ? "file://" + encodeURI(page.wallpaper).replace(/#/g, "%23").replace(/\?/g, "%3F") : ""
            sourceSize.width: 2 * page.width
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
        }
        // ---------- Image ----------

        // ---------- Tap Handler ----------
        TapHandler {
            onTapped: page.clicked()
        }
        // ---------- Tap Handler ----------

        // ---------- Hover Handler ----------
        HoverHandler {
            cursorShape: Qt.PointingHandCursor
        }
        // ---------- Hover Handler ----------

        // ---------- Windows ----------
        Repeater {
            // A new window has no place and size before the first request.
            model: ScriptModel {
                values: (page.workspace?.toplevels.values ?? [])
                    .filter(window => window.lastIpcObject?.size && !window.lastIpcObject.hidden)
            }

            ClippingRectangle {
                id: tile
                required property var modelData
                readonly property var info: modelData.lastIpcObject
                readonly property string appId: modelData.wayland?.appId || info?.class || ""

                x: ((info?.at?.[0] ?? 0) - page.screen.x) * page.factor
                y: ((info?.at?.[1] ?? 0) - page.screen.y) * page.factor
                // Fullscreen on top, then floating, then the last used. Never below
                // 0, that would be behind the wallpaper.
                z: (info?.fullscreen ? 3000 : info?.floating ? 2000 : 1000) - (info?.focusHistoryID ?? 0)
                width: (info?.size?.[0] ?? 0) * page.factor
                height: (info?.size?.[1] ?? 0) * page.factor
                radius: Theme.corner(5)
                color: Theme.surfaceHi

                // Until the picture is there
                IconImage {
                    anchors.centerIn: parent
                    visible: !picture.hasContent
                    implicitSize: Math.min(32, parent.width / 2, parent.height / 2)
                    source: IconIndex.source(DesktopEntries.heuristicLookup(tile.appId)?.icon ?? "")
                }

                ScreencopyView {
                    id: picture
                    anchors.fill: parent
                    captureSource: tile.modelData.wayland
                    live: true
                }
            }
        }
        // ---------- Windows ----------
    }
    // ---------- Picture ----------
}

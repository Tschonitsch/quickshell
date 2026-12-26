// DashboardTime.qml
// How long the computer was on today and how much of it was used. The ring has
// one part per program, next to it is how long each was used and since when it
// is open. A click shows its window.

import QtQuick
import QtQuick.Shapes
import Quickshell
import Quickshell.Widgets
import qs
import qs.bar
import qs.bar.popouts
import qs.launcher
import qs.settings.controls
import qs.config

ScreenTimeView {
    id: page

    // ---------- Computer ----------
    DashboardCard {
        id: computer
        width: parent.width
        height: 84
        onClicked: page.settingsRequested()

        SettingsText {
            id: on
            anchors.verticalCenter: parent.verticalCenter
            text: page.duration(ScreenTime.computerOn)
            color: Theme.accent
            font.pixelSize: 36
            font.weight: Font.Bold
        }

        SettingsText {
            anchors {
                left: on.right
                leftMargin: 12
                baseline: on.baseline
            }
            text: "computer on today"
            color: Theme.textMuted
        }

        Row {
            anchors {
                right: parent.right
                verticalCenter: parent.verticalCenter
            }
            spacing: 24

            Repeater {
                model: [
                    { name: ScreenTime.runningSince ? "uptime, since " + page.moment(ScreenTime.runningSince) : "uptime",
                        value: page.longDuration(ScreenTime.uptime) },
                    { name: "actively used", value: ScreenTime.computerOn > 0
                        ? Math.min(100, Math.round(page.total / ScreenTime.computerOn * 100)) + "%" : "–" }
                ]

                Column {
                    required property var modelData

                    SettingsText {
                        anchors.right: parent.right
                        text: parent.modelData.value
                        font.pixelSize: Theme.fontSizeXL
                        font.weight: Font.Bold
                    }

                    SettingsText {
                        anchors.right: parent.right
                        text: parent.modelData.name
                        color: Theme.textMuted
                        font.pixelSize: Theme.fontSizeSmall
                    }
                }
            }
        }
    }

    // ---------- Ring ----------
    Item {
        id: ring
        anchors.verticalCenter: rows.verticalCenter
        x: 12
        width: 296
        height: width
        readonly property int thickness: 26
        readonly property real radius: (width - thickness) / 2
        // Round ends reach over the end of a part, so that much is left free.
        readonly property real cap: thickness / radius * 180 / Math.PI
        readonly property real gap: page.parts.length > 1 ? cap + 4 : 0
        readonly property var angles: {
            const free = 360 - page.parts.length * gap;
            const found = [];
            let start = -90 + gap / 2;
            for (const part of page.parts) {
                const sweep = Math.max(0.1, free * part.seconds / page.total);
                found.push({ start: start, sweep: sweep });
                start += sweep + gap;
            }
            return found;
        }

        Shape {
            anchors.fill: parent
            visible: page.parts.length === 0
            preferredRendererType: Shape.CurveRenderer

            ShapePath {
                strokeWidth: ring.thickness
                strokeColor: Theme.surfaceHi
                fillColor: "transparent"

                PathAngleArc {
                    centerX: ring.width / 2
                    centerY: ring.height / 2
                    radiusX: ring.radius
                    radiusY: ring.radius
                    sweepAngle: 360
                }
            }
        }

        Repeater {
            model: ring.angles.length

            Shape {
                id: arc
                required property int index
                readonly property var angle: ring.angles[index]
                anchors.fill: parent
                preferredRendererType: Shape.CurveRenderer
                opacity: rows.pointed < 0 || rows.pointed === index ? 1 : 0.3

                Behavior on opacity {
                    NumberAnimation { duration: Theme.animMed }
                }

                ShapePath {
                    strokeWidth: ring.thickness
                    strokeColor: page.ink(arc.index)
                    fillColor: "transparent"
                    capStyle: ShapePath.RoundCap

                    PathAngleArc {
                        centerX: ring.width / 2
                        centerY: ring.height / 2
                        radiusX: ring.radius
                        radiusY: ring.radius
                        startAngle: arc.angle?.start ?? 0
                        sweepAngle: arc.angle?.sweep ?? 0
                    }
                }
            }
        }

        Column {
            anchors.centerIn: parent
            spacing: 4

            SettingsText {
                anchors.horizontalCenter: parent.horizontalCenter
                text: page.duration(rows.pointed < 0 ? page.total : page.parts[rows.pointed]?.seconds ?? 0)
                font.pixelSize: 40
                font.weight: Font.Bold
            }

            SettingsText {
                anchors.horizontalCenter: parent.horizontalCenter
                width: Math.min(implicitWidth, 190)
                elide: Text.ElideRight
                text: rows.pointed < 0 ? "used today" : page.parts[rows.pointed]?.name ?? ""
                textFormat: Text.PlainText
                color: Theme.textMuted
            }
        }
    }

    // ---------- Programs ----------
    Column {
        id: rows
        property int pointed: -1            // row below the mouse
        anchors {
            left: ring.right
            leftMargin: 36
            right: parent.right
            verticalCenter: parent.verticalCenter
            verticalCenterOffset: (computer.height + page.spacing) / 2
        }
        spacing: page.spacing

        Repeater {
            model: page.parts.length

            // Filled up to its share of the longest one
            Rectangle {
                id: row
                required property int index
                readonly property var entry: page.parts[index] ?? { id: "", name: "", seconds: 0 }
                readonly property real share: page.parts.length > 0 ? entry.seconds / page.longest : 0
                width: rows.width
                height: 56
                radius: Theme.corner(height / 2)
                color: mouse.containsMouse ? Theme.surfaceHi : Theme.surface

                Behavior on color {
                    ColorAnimation { duration: Theme.animMed }
                }

                ProgramLabel {
                    width: row.width
                    height: row.height
                    name: row.entry.name
                    note: page.since(row.entry.id)
                    color: Theme.text
                    noteColor: Theme.textMuted
                }

                // The same text again in dark, only visible on the filled part
                ClippingRectangle {
                    height: row.height
                    // Room for the icon on the left and the time on the right
                    width: height + (row.width - height - 96) * row.share
                    radius: row.radius
                    color: page.ink(row.index)

                    Behavior on width {
                        NumberAnimation { duration: 400; easing.type: Easing.OutCubic }
                    }

                    ProgramLabel {
                        width: row.width
                        height: row.height
                        name: row.entry.name
                        note: page.since(row.entry.id)
                        color: Theme.accentText
                        noteColor: Qt.alpha(Theme.accentText, 0.75)
                    }
                }

                // ---------- Icon ----------
                Rectangle {
                    x: 6
                    y: 6
                    width: row.height - 12
                    height: width
                    radius: Theme.corner(width / 2)
                    color: Theme.bg

                    TintedIcon {
                        id: icon
                        anchors.centerIn: parent
                        size: 26
                        ink: page.ink(row.index)
                        // Steam installs the icons of its games under this name.
                        source: row.entry.id === "" ? ""
                            : IconIndex.source(DesktopEntries.heuristicLookup(row.entry.id)?.icon
                                ?? row.entry.id.replace(/^steam_app_/, "steam_icon_"))
                    }

                    // Without an icon: a controller for games, otherwise a window
                    SettingsText {
                        anchors.centerIn: parent
                        visible: icon.status !== Image.Ready
                        text: row.entry.id === "" ? "\uf141" : /^steam_app_/.test(row.entry.id) ? "\uf11b" : "\uf2d0"
                        color: page.ink(row.index)
                        font.family: Theme.fontIcon
                        font.pixelSize: 18
                    }
                }

                SettingsText {
                    anchors {
                        right: parent.right
                        rightMargin: 20
                        verticalCenter: parent.verticalCenter
                    }
                    text: page.duration(row.entry.seconds)
                    font.pixelSize: Theme.fontSizeLarge
                    font.weight: Font.Bold
                }

                MouseArea {
                    id: mouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: page.show(row.entry.id)
                    onContainsMouseChanged: {
                        if (containsMouse)
                            rows.pointed = row.index;
                        else if (rows.pointed === row.index)
                            rows.pointed = -1;
                    }
                }
            }
        }

        SettingsText {
            visible: page.parts.length === 0
            text: "Nothing used yet today"
            color: Theme.textMuted
        }
    }
}

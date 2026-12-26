// NotificationQuiet.qml
// What the notification center shows without notifications: a bell in a ring
// with one part per app, the apps of today and when their messages came.

import QtQuick
import QtQuick.Shapes
import qs
import qs.bar
import qs.notifications
import qs.settings.controls

Flickable {
    id: quiet
    property string subtitle
    clip: true
    boundsBehavior: Flickable.StopAtBounds
    contentHeight: column.height

    // The three with the most, everything else together
    readonly property var parts: {
        const all = NotificationStats.apps;
        const first = all.slice(0, all.length > 4 ? 3 : 4);
        const rest = all.slice(first.length);
        if (rest.length > 0)
            first.push({ name: rest.length + " others", icon: "",
                count: rest.reduce((sum, entry) => sum + entry.count, 0) });
        return first;
    }

    // Only colors of the theme, as for the screen time
    function ink(index) {
        const step = Theme.bg.hslLightness < 0.5 ? 0.16 : 0.12;
        return Qt.tint(Theme.accent, Qt.alpha(Theme.bg, index * step));
    }

    Column {
        id: column
        width: parent.width
        spacing: 10

        // ---------- Bell ----------
        Item {
            id: ring
            anchors.horizontalCenter: parent.horizontalCenter
            width: 240
            height: width
            readonly property int thickness: 14
            readonly property real radius: (width - thickness) / 2
            // Round ends reach over the end of a part, so that much is left free.
            readonly property real gap: quiet.parts.length > 1 ? thickness / radius * 180 / Math.PI + 5 : 0
            readonly property var angles: {
                const free = 360 - quiet.parts.length * gap;
                let start = -90 + gap / 2;
                return quiet.parts.map(part => {
                    const sweep = Math.max(0.1, free * part.count / NotificationStats.total);
                    const found = { start: start, sweep: sweep };
                    start += sweep + gap;
                    return found;
                });
            }

            Rectangle {
                anchors.centerIn: parent
                width: 180
                height: width
                radius: width / 2
                color: Theme.surface
            }

            // Without messages today an empty ring
            Rectangle {
                anchors.fill: parent
                visible: quiet.parts.length === 0
                radius: width / 2
                color: "transparent"
                border.width: ring.thickness
                border.color: Theme.surfaceHi
            }

            Repeater {
                model: ring.angles.length

                Shape {
                    id: arc
                    required property int index
                    anchors.fill: parent
                    preferredRendererType: Shape.CurveRenderer

                    ShapePath {
                        strokeWidth: ring.thickness
                        strokeColor: quiet.ink(arc.index)
                        fillColor: "transparent"
                        capStyle: ShapePath.RoundCap

                        PathAngleArc {
                            centerX: ring.width / 2
                            centerY: ring.height / 2
                            radiusX: ring.radius
                            radiusY: ring.radius
                            startAngle: ring.angles[arc.index]?.start ?? 0
                            sweepAngle: ring.angles[arc.index]?.sweep ?? 0
                        }
                    }
                }
            }

            SettingsText {
                anchors.centerIn: parent
                text: "\uf0f3"
                color: Theme.accent
                font.family: Theme.fontIcon
                font.pixelSize: 80
            }
        }

        Column {
            width: parent.width
            spacing: 2
            bottomPadding: 6

            SettingsText {
                anchors.horizontalCenter: parent.horizontalCenter
                text: "All quiet"
                color: Theme.accent
                font.pixelSize: Theme.fontSizeXL
                font.weight: Font.Bold
            }

            SettingsText {
                anchors.horizontalCenter: parent.horizontalCenter
                text: quiet.subtitle
                color: Theme.textMuted
            }
        }

        // ---------- Apps ----------
        Rectangle {
            visible: quiet.parts.length > 0
            width: parent.width
            height: apps.height + 24
            radius: Theme.corner(20)
            color: Theme.surface

            Column {
                id: apps
                x: 14
                y: 12
                width: parent.width - 28
                spacing: 10

                Repeater {
                    model: quiet.parts.length

                    Item {
                        id: app
                        required property int index
                        readonly property var entry: quiet.parts[index] ?? { name: "", count: 0, icon: "" }
                        width: apps.width
                        height: 34

                        Rectangle {
                            id: circle
                            width: 34
                            height: width
                            radius: Theme.corner(width / 2)
                            color: Theme.surfaceHi

                            TintedIcon {
                                id: icon
                                anchors.centerIn: parent
                                size: 20
                                ink: quiet.ink(app.index)
                                source: app.entry.icon
                            }

                            SettingsText {
                                anchors.centerIn: parent
                                visible: icon.status !== Image.Ready
                                text: "\uf0f3"
                                color: quiet.ink(app.index)
                                font.family: Theme.fontIcon
                                font.pixelSize: 15
                            }
                        }

                        SettingsText {
                            anchors {
                                left: circle.right
                                leftMargin: 12
                                right: count.left
                                rightMargin: 12
                            }
                            elide: Text.ElideRight
                            text: app.entry.name
                            textFormat: Text.PlainText
                        }

                        // Share of the app with the most
                        Rectangle {
                            x: circle.width + 12
                            anchors.bottom: parent.bottom
                            anchors.bottomMargin: 3
                            width: Math.max(height, (app.width - x - 40) * app.entry.count
                                / Math.max(1, ...quiet.parts.map(part => part.count)))
                            height: 6
                            radius: Theme.corner(3)
                            color: quiet.ink(app.index)
                        }

                        SettingsText {
                            id: count
                            anchors {
                                right: parent.right
                                verticalCenter: parent.verticalCenter
                            }
                            text: app.entry.count
                            color: Theme.textMuted
                        }
                    }
                }
            }
        }

        // ---------- Over the Day ----------
        Rectangle {
            width: parent.width
            height: 130
            radius: Theme.corner(20)
            color: Theme.surface

            SettingsText {
                x: 16
                y: 12
                text: "\uf080  Over the day"
                color: Theme.accent
                font.weight: Font.Bold
            }

            // Two hours per bar
            Row {
                id: bars
                readonly property var values: Array.from({ length: 12 },
                    (_, index) => NotificationStats.hours[2 * index] + NotificationStats.hours[2 * index + 1])
                readonly property int most: Math.max(1, ...values)
                x: 16
                width: parent.width - 32
                height: 54
                anchors.bottom: parent.bottom
                anchors.bottomMargin: 30
                spacing: 6

                Repeater {
                    model: 12

                    Rectangle {
                        required property int index
                        anchors.bottom: parent.bottom
                        width: (bars.width - 11 * bars.spacing) / 12
                        height: 4 + (bars.height - 4) * bars.values[index] / bars.most
                        radius: Theme.corner(4)
                        color: bars.values[index] > 0 ? Theme.accent : Theme.surfaceHi
                    }
                }
            }

            Repeater {
                model: ["0", "6", "12", "18", "24"]

                SettingsText {
                    required property string modelData
                    required property int index
                    x: 16 + (bars.width - width) * index / 4
                    anchors.bottom: parent.bottom
                    anchors.bottomMargin: 10
                    text: modelData
                    color: Theme.textMuted
                    font.pixelSize: Theme.fontSizeSmall
                }
            }
        }
    }
}

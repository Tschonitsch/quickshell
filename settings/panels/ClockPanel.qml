// ClockPanel.qml
// Local time, a globe to turn and the time in large capitals.

import QtQuick
import Quickshell
import Quickshell.Io
import qs
import qs.settings.panels

Item {
    id: panel
    readonly property var names: Qt.locale("en_US")

    // Fills the window below the heading.
    implicitHeight: Math.max(340, (Window.height || 760) - 92)

    // ---------- Capitals ----------
    readonly property var capitals: [
        { name: "Berlin", zone: "Europe/Berlin", lat: 52.5, lon: 13.4 },
        { name: "London", zone: "Europe/London", lat: 51.5, lon: -0.1 },
        { name: "Paris", zone: "Europe/Paris", lat: 48.9, lon: 2.4 },
        { name: "Madrid", zone: "Europe/Madrid", lat: 40.4, lon: -3.7 },
        { name: "Rome", zone: "Europe/Rome", lat: 41.9, lon: 12.5 },
        { name: "Ankara", zone: "Europe/Istanbul", lat: 39.9, lon: 32.9 },
        { name: "Moscow", zone: "Europe/Moscow", lat: 55.8, lon: 37.6 },
        { name: "Cairo", zone: "Africa/Cairo", lat: 30, lon: 31.2 },
        { name: "Nairobi", zone: "Africa/Nairobi", lat: -1.3, lon: 36.8 },
        { name: "Pretoria", zone: "Africa/Johannesburg", lat: -25.7, lon: 28.2 },
        { name: "New Delhi", zone: "Asia/Kolkata", lat: 28.6, lon: 77.2 },
        { name: "Bangkok", zone: "Asia/Bangkok", lat: 13.8, lon: 100.5 },
        { name: "Jakarta", zone: "Asia/Jakarta", lat: -6.2, lon: 106.8 },
        { name: "Beijing", zone: "Asia/Shanghai", lat: 39.9, lon: 116.4 },
        { name: "Seoul", zone: "Asia/Seoul", lat: 37.6, lon: 127 },
        { name: "Tokyo", zone: "Asia/Tokyo", lat: 35.7, lon: 139.7 },
        { name: "Canberra", zone: "Australia/Sydney", lat: -35.3, lon: 149.1 },
        { name: "Wellington", zone: "Pacific/Auckland", lat: -41.3, lon: 174.8 },
        { name: "Washington", zone: "America/New_York", lat: 38.9, lon: -77 },
        { name: "Ottawa", zone: "America/Toronto", lat: 45.4, lon: -75.7 },
        { name: "Mexico City", zone: "America/Mexico_City", lat: 19.4, lon: -99.1 },
        { name: "Lima", zone: "America/Lima", lat: -12, lon: -77 },
        { name: "Brasília", zone: "America/Sao_Paulo", lat: -15.8, lon: -47.9 },
        { name: "Buenos Aires", zone: "America/Argentina/Buenos_Aires", lat: -34.6, lon: -58.4 }
    ]

    // ---------- Time Zones ----------
    // QML knows only the local zone, so the system tells the current offsets
    // (including daylight saving) in minutes: { "Europe/Berlin": 60 }
    property var offsets: ({})

    Process {
        id: reader
        command: ["sh", "-c", 'for zone; do echo "$zone $(TZ="$zone" date +%z)"; done', "sh",
            ...panel.capitals.map(city => city.zone)]
        stdout: StdioCollector {
            onStreamFinished: {
                const found = {};
                for (const line of text.trim().split("\n")) {
                    const parts = line.match(/^(\S+) ([+-])(\d\d)(\d\d)$/);
                    if (parts)
                        found[parts[1]] = (parts[2] === "-" ? -1 : 1) * (Number(parts[3]) * 60 + Number(parts[4]));
                }
                panel.offsets = found;
            }
        }
    }

    Timer {
        interval: 5 * 60 * 1000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: reader.running = true
    }

    SystemClock {
        id: seconds
        precision: SystemClock.Seconds
    }

    SystemClock {
        id: minutes
        precision: SystemClock.Minutes
    }

    // Name, position, time and difference to the local time of every capital
    readonly property var cities: capitals.map(city => {
        const now = minutes.date;
        const known = offsets[city.zone] !== undefined;
        const ahead = known ? offsets[city.zone] + now.getTimezoneOffset() : 0;
        const there = new Date(now.getTime() + ahead * 60000);
        const time = known ? Qt.formatDateTime(there, "HH:mm") : "--:--";
        const hours = Math.abs(ahead) / 60;
        const day = there.getDate() === now.getDate() ? "" : ahead > 0 ? "tomorrow" : "yesterday";
        const difference = !known ? "" : ahead === 0 ? "same time"
            : (ahead > 0 ? "+" : "−") + (hours % 1 === 0 ? hours : hours.toFixed(2).replace(/0$/, "")) + " h";
        return {
            name: city.name, lat: city.lat, lon: city.lon, time: time,
            label: city.name + " " + time,
            details: [difference, day].filter(part => part !== "").join(" · ")
        };
    })

    // ---------- Selection ----------
    property string selected: "Berlin"

    function select(name) {
        const city = capitals.find(entry => entry.name === name);
        selected = name;
        globe.turnTo(city.lat, city.lon);
    }

    // ---------- Globe ----------
    Rectangle {
        anchors {
            left: parent.left
            right: list.left
            rightMargin: 12
        }
        height: parent.height
        radius: Theme.corner(24)
        color: Theme.surface

        Globe {
            id: globe
            anchors {
                fill: parent
                topMargin: 70
                bottomMargin: 6
            }
            places: panel.cities
            selectedName: panel.selected
            onPlaceClicked: name => panel.select(name)
        }

        // ---------- Local Time ----------
        Column {
            x: 22
            y: 14

            Text {
                text: Qt.formatDateTime(seconds.date, "HH:mm:ss")
                color: Theme.accent
                font.family: Theme.fontMono
                font.pixelSize: 34
                font.weight: Font.Bold
            }

            Text {
                text: panel.names.toString(seconds.date, "dddd, d MMMM yyyy")
                color: Theme.textMuted
                font.family: Theme.fontMono
                font.pixelSize: Theme.fontSizeSmall
            }
        }
    }

    // ---------- List ----------
    Rectangle {
        id: list
        anchors.right: parent.right
        width: 250
        height: parent.height
        radius: Theme.corner(24)
        color: Theme.surface

        ListView {
            anchors {
                fill: parent
                margins: 12
            }
            clip: true
            spacing: 2
            boundsBehavior: Flickable.StopAtBounds
            model: panel.capitals.length

            delegate: Rectangle {
                id: entry
                required property int index
                readonly property var city: panel.cities[index]
                readonly property bool isSelected: city.name === panel.selected
                readonly property color ink: isSelected ? Theme.accentText : Theme.text

                width: ListView.view.width
                height: 46
                radius: Theme.corner(18)
                color: isSelected ? Theme.accent : entryMouse.containsMouse ? Theme.surfaceHi : "transparent"

                Column {
                    anchors {
                        left: parent.left
                        leftMargin: 14
                        verticalCenter: parent.verticalCenter
                    }
                    spacing: 1

                    Text {
                        text: entry.city.name
                        color: entry.ink
                        font.family: Theme.fontMono
                        font.pixelSize: Theme.fontSizeNormal
                        font.weight: Font.DemiBold
                    }

                    Text {
                        text: entry.city.details
                        color: entry.ink
                        opacity: 0.65
                        font.family: Theme.fontMono
                        font.pixelSize: Theme.fontSizeSmall
                    }
                }

                Text {
                    anchors {
                        right: parent.right
                        rightMargin: 14
                        verticalCenter: parent.verticalCenter
                    }
                    text: entry.city.time
                    color: entry.ink
                    font.family: Theme.fontMono
                    font.pixelSize: Theme.fontSizeLarge
                    font.weight: Font.Bold
                }

                MouseArea {
                    id: entryMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: panel.select(entry.city.name)
                }
            }
        }
    }
}

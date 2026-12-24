// ClaudePanel.qml
// Plan limits and activity of Claude Code. The limits come from its own /usage
// command, which costs no tokens; no login data is read here.

import QtQuick
import Quickshell
import Quickshell.Io
import qs
import qs.settings.controls
import qs.settings.panels

Column {
    id: panel
    spacing: 12

    // ---------- State ----------
    property var limits: []             // { name, percent, resets }
    property string error
    property var activity: null         // see scripts/claude-activity.py
    property date updated
    readonly property var today: activity?.days[activity.days.length - 1] ?? null
    readonly property int busiest: Math.max(1, ...(activity?.days.map(day => day.output) ?? []))
    readonly property var names: Qt.locale("en_US")

    function amount(tokens) {
        return tokens >= 1e6 ? (tokens / 1e6).toFixed(1) + " M"
            : tokens >= 1e3 ? (tokens / 1e3).toFixed(1) + " k" : String(tokens);
    }

    function total(key) {
        return activity.days.reduce((sum, day) => sum + day[key], 0);
    }

    // claude-opus-5-6 -> Opus 5.6
    function modelName(id) {
        const parts = id.match(/^claude-([a-z]+)-(\d+)(?:-(\d{1,2}))?(?!\d)/);
        return parts ? parts[1][0].toUpperCase() + parts[1].slice(1) + " " + parts[2]
            + (parts[3] ? "." + parts[3] : "") : id;
    }

    function refresh() {
        limitReader.running = true;
        activityReader.running = true;
    }

    Timer {
        interval: 2 * 60 * 1000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: panel.refresh()
    }

    // ---------- Limits ----------
    Process {
        id: limitReader
        workingDirectory: Quickshell.env("HOME")
        command: ["sh", "-c", 'PATH="$HOME/.local/bin:$PATH"; exec timeout 20 claude -p /usage --output-format json --no-session-persistence < /dev/null']
        stdout: StdioCollector {
            onStreamFinished: {
                const found = [];
                try {
                    // "Current session: 42% used · ... · resets Dec 24, 10pm (Europe/Berlin)"
                    for (const line of JSON.parse(text).result.split("\n")) {
                        const parts = line.match(/^(Current [^:]+): (\d+)% used(.*)$/);
                        if (parts)
                            found.push({
                                name: parts[1] === "Current session" ? "5-hour limit"
                                    : parts[1].replace("Current week", "Weekly limit"),
                                percent: Number(parts[2]),
                                resets: parts[3].match(/resets (.+?)(?: \([^)]*\))?$/)?.[1] ?? ""
                            });
                    }
                } catch (problem) {
                    // handled as an error below
                }
                if (found.length > 0) {
                    panel.limits = found;
                    panel.updated = new Date();
                }
                panel.error = found.length > 0 ? "" : "Claude Code did not report any limits";
            }
        }
    }

    // ---------- Activity ----------
    Process {
        id: activityReader
        command: ["python3", Quickshell.shellPath("settings/scripts/claude-activity.py")]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    panel.activity = JSON.parse(text);
                } catch (problem) {
                    console.warn("Claude: cannot read the activity");
                }
            }
        }
    }

    // ---------- Limits Card ----------
    SettingsCard {
        title: "Plan limits"

        Repeater {
            model: panel.limits

            Column {
                id: limit
                required property var modelData
                width: parent.width
                bottomPadding: 6
                spacing: 8

                Item {
                    width: parent.width
                    height: 22

                    SettingsText {
                        text: limit.modelData.name
                        font.weight: Font.DemiBold
                    }

                    SettingsText {
                        anchors.right: parent.right
                        text: limit.modelData.percent + "% used"
                        font.weight: Font.DemiBold
                        color: limit.modelData.percent >= 90 ? Theme.error : Theme.text
                    }
                }

                Rectangle {
                    width: parent.width
                    height: 16
                    radius: Theme.corner(8)
                    color: Theme.surfaceHi

                    Rectangle {
                        width: Math.max(parent.height, parent.width * Math.min(100, limit.modelData.percent) / 100)
                        height: parent.height
                        radius: Theme.corner(8)
                        color: limit.modelData.percent >= 90 ? Theme.error : Theme.accent
                    }
                }

                SettingsText {
                    visible: limit.modelData.resets !== ""
                    text: "Resets " + limit.modelData.resets
                    color: Theme.textMuted
                    font.pixelSize: Theme.fontSizeSmall
                }
            }
        }

        Item {
            width: parent.width
            height: 32

            SettingsText {
                anchors.verticalCenter: parent.verticalCenter
                text: panel.error || (panel.limits.length > 0
                    ? "Updated " + Qt.formatDateTime(panel.updated, "HH:mm") : "Loading…")
                color: panel.error ? Theme.error : Theme.textMuted
                font.pixelSize: Theme.fontSizeSmall
            }

            SettingsButton {
                anchors.right: parent.right
                text: "Refresh"
                enabled: !limitReader.running
                onClicked: panel.refresh()
            }
        }
    }

    // ---------- Days ----------
    SettingsCard {
        visible: panel.activity !== null
        title: "Written by Claude, last 7 days (tokens)"

        Row {
            id: chart
            width: parent.width

            Repeater {
                model: panel.activity?.days ?? []

                Column {
                    id: bar
                    required property var modelData
                    required property int index
                    width: chart.width / 7
                    spacing: 6

                    SettingsText {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: panel.amount(bar.modelData.output)
                        font.pixelSize: Theme.fontSizeSmall
                    }

                    Item {
                        width: parent.width
                        height: 110

                        Rectangle {
                            anchors {
                                bottom: parent.bottom
                                horizontalCenter: parent.horizontalCenter
                            }
                            width: Math.min(56, parent.width - 16)
                            height: Math.max(4, parent.height * bar.modelData.output / panel.busiest)
                            radius: Math.min(12, height / 2)
                            color: bar.index === 6 ? Theme.accent : Theme.surfaceHi
                        }
                    }

                    SettingsText {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: bar.index === 6 ? "Today" : panel.names.dayName(
                            new Date(bar.modelData.date + "T12:00:00").getDay(), Locale.ShortFormat)
                        color: Theme.textMuted
                        font.pixelSize: Theme.fontSizeSmall
                    }
                }
            }
        }
    }

    // ---------- Details ----------
    SettingsCard {
        visible: panel.activity !== null
        title: "Claude Code on this computer"

        Repeater {
            model: panel.today ? [
                ["", "Today", "7 days"],
                ["Requests", panel.today.requests, panel.total("requests")],
                ["Written", panel.amount(panel.today.output), panel.amount(panel.total("output"))],
                ["Read", panel.amount(panel.today.input), panel.amount(panel.total("input"))],
                ["Read from cache", panel.amount(panel.today.cached), panel.amount(panel.total("cached"))]
            ] : []

            Item {
                id: line
                required property var modelData
                required property int index
                width: parent.width
                height: 20

                Repeater {
                    model: 3

                    SettingsText {
                        required property int index
                        x: index === 0 ? 0 : line.width - (3 - index) * 130
                        width: index === 0 ? implicitWidth : 130
                        horizontalAlignment: index === 0 ? Text.AlignLeft : Text.AlignRight
                        text: line.modelData[index]
                        color: index === 0 || line.index === 0 ? Theme.textMuted : Theme.text
                    }
                }
            }
        }

        SettingsText {
            width: parent.width
            wrapMode: Text.Wrap
            text: "Models: " + Object.entries(panel.activity?.models ?? {}).sort((a, b) => b[1] - a[1])
                .map(entry => panel.modelName(entry[0]) + " (" + panel.amount(entry[1]) + ")").join(", ")
            color: Theme.textMuted
            font.pixelSize: Theme.fontSizeSmall
        }
    }
}

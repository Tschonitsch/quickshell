// ClaudePanel.qml
// Plan limits (see ClaudeUsage.qml) and activity of Claude Code.

// ---------- Imports ----------
import QtQuick
import Quickshell
import Quickshell.Io
import qs
import qs.settings.controls
import qs.settings.panels
import qs.config
// ---------- Imports ----------

Column {
    // ---------- Properties ----------
    id: panel
    spacing: 12
    // ---------- Properties ----------

    // ---------- State ----------
    readonly property var limits: ClaudeUsage.limits
    property var activity: null         // see scripts/claude-activity.py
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
        ClaudeUsage.refresh();
        activityReader.running = true;
    }

    Timer {
        interval: 2 * 60 * 1000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: panel.refresh()
    }
    // ---------- State ----------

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
    // ---------- Activity ----------

    // ---------- Limits Card ----------
    SettingsCard {
        // ---------- Properties ----------
        icon: "\udb80\ude9a"
        title: "Plan limits"
        // ---------- Properties ----------

        // ---------- Limit ----------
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
                    text: "Resets " + TimeText.inside(limit.modelData.resets)
                    color: Theme.textMuted
                    font.pixelSize: Theme.fontSizeSmall
                }
            }
        }
        // ---------- Limit ----------

        // ---------- Limit Heading ----------
        Item {
            width: parent.width
            height: 32

            SettingsText {
                anchors.verticalCenter: parent.verticalCenter
                text: ClaudeUsage.error || (panel.limits.length > 0
                    ? "Updated " + TimeText.time(ClaudeUsage.updated) : "Loading…")
                color: ClaudeUsage.error ? Theme.error : Theme.textMuted
                font.pixelSize: Theme.fontSizeSmall
            }

            SettingsButton {
                anchors.right: parent.right
                text: "Refresh"
                enabled: !ClaudeUsage.loading
                onClicked: panel.refresh()
            }
        }
        // ---------- Limit Heading ----------
    }
    // ---------- Limits Card ----------

    // ---------- Extra Credit ----------
    SettingsCard {
        // ---------- Properties ----------
        id: extra
        readonly property var credit: ClaudeUsage.credit
        readonly property real share: credit?.limit > 0 ? Math.min(1, credit.used / credit.limit) : 0
        visible: credit !== null
        icon: "\udb80\udd9b"
        title: "Extra usage credit"
        // ---------- Properties ----------

        // ---------- Credit Used ----------
        Item {
            width: parent.width
            height: 22

            SettingsText {
                text: "Used this month"
                font.weight: Font.DemiBold
            }

            SettingsText {
                anchors.right: parent.right
                text: !extra.credit ? "" : extra.credit.format(extra.credit.used)
                    + (extra.credit.limit === null ? "" : " of " + extra.credit.format(extra.credit.limit))
                font.weight: Font.DemiBold
                color: extra.share >= 0.9 ? Theme.error : Theme.text
            }
        }
        // ---------- Credit Used ----------

        // ---------- Credit Bar ----------
        Rectangle {
            visible: extra.credit?.limit > 0
            width: parent.width
            height: 16
            radius: Theme.corner(8)
            color: Theme.surfaceHi

            Rectangle {
                visible: extra.share > 0
                width: Math.max(parent.height, parent.width * extra.share)
                height: parent.height
                radius: Theme.corner(8)
                color: extra.share >= 0.9 ? Theme.error : Theme.accent
            }
        }
        // ---------- Credit Bar ----------

        // ---------- Credit Note ----------
        SettingsText {
            width: parent.width
            wrapMode: Text.Wrap
            text: {
                const credit = extra.credit;
                if (!credit)
                    return "";
                const parts = [credit.enabled ? "On, pays when a plan limit is reached" : "Turned off"];
                if (credit.limit === null)
                    parts.push("no monthly limit");
                else
                    parts.push(credit.format(Math.max(0, credit.limit - credit.used)) + " left until the monthly limit");
                if (credit.balance !== null)
                    parts.push("balance " + credit.format(credit.balance));
                return parts.join(" · ");
            }
            color: Theme.textMuted
            font.pixelSize: Theme.fontSizeSmall
        }
        // ---------- Credit Note ----------
    }
    // ---------- Extra Credit ----------

    // ---------- Days ----------
    SettingsCard {
        visible: panel.activity !== null
        icon: "\udb80\udfeb"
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
                            radius: Theme.corner(Math.min(12, height / 2))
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
    // ---------- Days ----------

    // ---------- Details ----------
    SettingsCard {
        visible: panel.activity !== null
        icon: "\udb80\udd8d"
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
    // ---------- Details ----------
}

// DashboardGitHub.qml
// Own activity on GitHub: one square per day of the last year, the more the
// brighter, and the repositories that were changed last. A click opens the page.

// ---------- Imports ----------
import QtQuick
import qs
import qs.bar.popouts
import qs.settings.controls
// ---------- Imports ----------

Item {
    // ---------- Properties ----------
    id: page
    signal opened()                     // something in the browser
    readonly property int spacing: 12
    property var pointed: null          // day below the mouse
    // ---------- Properties ----------

    // ---------- On Completed ----------
    Component.onCompleted: GitHubActivity.refresh()
    // ---------- On Completed ----------

    // ---------- Functions ----------
    function open(url) {
        Qt.openUrlExternally(url);
        opened();
    }

    function count(number, word) {
        return number + " " + word + (number === 1 ? "" : "s");
    }

    function dayName(day) {
        return Qt.formatDate(new Date(day.date + "T12:00:00"), "d MMMM yyyy");
    }

    function ago(time) {
        const minutes = Math.max(0, Math.floor((Date.now() - time) / 60000));
        if (minutes < 60)
            return minutes + " min ago";
        if (minutes < 1440)
            return Math.floor(minutes / 60) + " h ago";
        return count(Math.floor(minutes / 1440), "day") + " ago";
    }
    // ---------- Functions ----------

    // ---------- Year ----------
    DashboardCard {
        // ---------- Properties ----------
        id: year
        width: parent.width
        height: 226
        // ---------- Properties ----------
        // ---------- On Clicked ----------
        onClicked: page.open("https://github.com/" + GitHubActivity.login)
        // ---------- On Clicked ----------

        // ---------- Total ----------
        SettingsText {
            id: total
            text: GitHubActivity.total
            color: Theme.accent
            font.pixelSize: 36
            font.weight: Font.Bold
        }
        // ---------- Total ----------

        // ---------- Settings Text: contributions in the last year ----------
        SettingsText {
            anchors {
                left: total.right
                leftMargin: 12
                baseline: total.baseline
            }
            text: "contributions in the last year"
            color: Theme.textMuted
        }
        // ---------- Settings Text: contributions in the last year ----------

        // ---------- Totals ----------
        Row {
            anchors {
                right: parent.right
                verticalCenter: total.verticalCenter
            }
            spacing: 24

            Repeater {
                model: [
                    { name: "today", value: GitHubActivity.today },
                    { name: "days in a row", value: GitHubActivity.streak },
                    { name: "best day", value: GitHubActivity.best?.count ?? 0 }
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
                        text: parent.modelData.name
                        color: Theme.textMuted
                        font.pixelSize: Theme.fontSizeSmall
                    }
                }
            }
        }
        // ---------- Totals ----------

        // ---------- Squares ----------
        Item {
            id: squares
            readonly property int gap: 3
            readonly property real step: (width + gap) / Math.max(1, GitHubActivity.weeks.length)
            anchors {
                left: parent.left
                right: parent.right
                bottom: hint.top
                bottomMargin: 8
            }
            height: 7 * step - gap

            Repeater {
                model: GitHubActivity.weeks

                Item {
                    id: week
                    required property var modelData
                    required property int index
                    x: index * squares.step

                    // Month above its first full week
                    SettingsText {
                        y: -18
                        visible: Number(week.modelData[0].date.slice(8)) <= 7
                            && week.index < GitHubActivity.weeks.length - 2
                        text: Qt.formatDate(new Date(week.modelData[0].date + "T12:00:00"), "MMM")
                        color: Theme.textMuted
                        font.pixelSize: Theme.fontSizeSmall
                    }

                    Repeater {
                        model: week.modelData

                        Rectangle {
                            id: square
                            required property var modelData
                            // The first week may not start on a Sunday.
                            y: new Date(modelData.date + "T12:00:00").getDay() * squares.step
                            width: squares.step - squares.gap
                            height: width
                            radius: Theme.corner(3)
                            color: modelData.level === 0 ? Theme.surfaceHi
                                : Qt.alpha(Theme.accent, [0, 0.3, 0.5, 0.75, 1][modelData.level])
                            border.width: page.pointed === modelData ? 1 : 0
                            border.color: Theme.text

                            HoverHandler {
                                onHoveredChanged: {
                                    if (hovered)
                                        page.pointed = square.modelData;
                                    else if (page.pointed === square.modelData)
                                        page.pointed = null;
                                }
                            }
                        }
                    }
                }
            }
        }
        // ---------- Squares ----------

        // ---------- Day or Problem ----------
        SettingsText {
            id: hint
            anchors {
                left: parent.left
                right: parent.right
                bottom: parent.bottom
            }
            elide: Text.ElideRight
            text: GitHubActivity.error !== "" ? GitHubActivity.error
                : page.pointed ? page.count(page.pointed.count, "contribution") + " on " + page.dayName(page.pointed)
                : GitHubActivity.login !== "" ? "github.com/" + GitHubActivity.login
                : GitHubActivity.loading ? "Loading …" : ""
            color: GitHubActivity.error !== "" ? Theme.error : Theme.textMuted
            font.pixelSize: Theme.fontSizeSmall
        }
        // ---------- Day or Problem ----------
    }
    // ---------- Year ----------

    // ---------- Repositories ----------
    Grid {
        // ---------- Properties ----------
        id: grid
        anchors {
            top: year.bottom
            topMargin: page.spacing
            bottom: parent.bottom
        }
        width: parent.width
        columns: 2
        spacing: page.spacing
        // ---------- Properties ----------

        // ---------- Repository ----------
        Repeater {
            // ---------- Properties ----------
            model: GitHubActivity.repositories
            // ---------- Properties ----------

            // ---------- Repository ----------
            DashboardCard {
                // ---------- Properties ----------
                id: repository
                required property var modelData
                width: (grid.width - page.spacing) / 2
                height: (grid.height - page.spacing) / 2
                // ---------- Properties ----------
                // ---------- On Clicked ----------
                onClicked: page.open(modelData.url)
                // ---------- On Clicked ----------

                // ---------- Icon ----------
                SettingsText {
                    id: icon
                    text: repository.modelData.hidden ? "\uf023" : "\uf09b"     // lock, GitHub
                    color: Theme.accent
                    font.family: Theme.fontIcon
                    font.pixelSize: Theme.fontSizeLarge
                }
                // ---------- Icon ----------

                // ---------- Repository Name ----------
                SettingsText {
                    anchors {
                        left: icon.right
                        leftMargin: 10
                        right: time.left
                        rightMargin: 8
                        verticalCenter: icon.verticalCenter
                    }
                    elide: Text.ElideRight
                    text: repository.modelData.name
                    textFormat: Text.PlainText
                    font.weight: Font.Bold
                }
                // ---------- Repository Name ----------

                // ---------- Time ----------
                SettingsText {
                    id: time
                    anchors {
                        right: parent.right
                        verticalCenter: icon.verticalCenter
                    }
                    text: page.ago(repository.modelData.pushed)
                    color: Theme.textMuted
                    font.pixelSize: Theme.fontSizeSmall
                }
                // ---------- Time ----------

                // ---------- Commit Message ----------
                SettingsText {
                    anchors {
                        left: parent.left
                        right: language.left
                        rightMargin: 12
                        bottom: parent.bottom
                    }
                    elide: Text.ElideRight
                    text: repository.modelData.message
                    textFormat: Text.PlainText
                    color: Theme.textDim
                    font.pixelSize: Theme.fontSizeSmall
                }
                // ---------- Commit Message ----------

                // ---------- Language ----------
                SettingsText {
                    id: language
                    anchors {
                        right: parent.right
                        bottom: parent.bottom
                    }
                    text: repository.modelData.language
                    color: Theme.accent
                    font.pixelSize: Theme.fontSizeSmall
                }
                // ---------- Language ----------
            }
            // ---------- Repository ----------
        }
        // ---------- Repository ----------
    }
    // ---------- Repositories ----------
}

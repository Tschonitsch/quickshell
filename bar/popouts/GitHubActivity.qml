// GitHubActivity.qml
// Contributions of the last year and the latest repositories of the signed-in
// GitHub account. Read with the GitHub CLI, which keeps the login to itself. The
// last answer is saved, so something is there at once and without internet.

// ---------- Imports ----------
pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
// ---------- Imports ----------

Singleton {
    // ---------- Properties ----------
    id: store
    // ---------- Properties ----------

    // ---------- State ----------
    property string login
    property int total: 0
    property var weeks: []              // lists of { date, count, level 0-4 }
    property var repositories: []       // { name, url, hidden, language, pushed, message }
    property string error
    property real updated: 0            // ms since 1970
    readonly property bool loading: reader.running

    readonly property var days: [].concat(...weeks)
    readonly property int today: days[days.length - 1]?.count ?? 0
    // Days in a row. One without anything yet today does not end it.
    readonly property int streak: {
        let last = days.length - 1;
        if (last >= 0 && days[last].count === 0)
            last--;
        let first = last;
        while (first >= 0 && days[first].count > 0)
            first--;
        return last - first;
    }
    readonly property var best: days.reduce((most, day) => day.count > (most?.count ?? 0) ? day : most, null)

    // Called whenever the page is shown.
    function refresh() {
        if (Date.now() - updated > 30000)
            reader.running = true;
    }
    // ---------- State ----------

    // ---------- Reading ----------
    readonly property string query: `{ viewer { login
        contributionsCollection { contributionCalendar { totalContributions
            weeks { contributionDays { date contributionCount contributionLevel } } } }
        repositories(first: 4, ownerAffiliations: OWNER, orderBy: { field: PUSHED_AT, direction: DESC }) {
            nodes { name url isPrivate pushedAt primaryLanguage { name }
                defaultBranchRef { target { ... on Commit { messageHeadline } } } } } } }`

    function parse(text) {
        const viewer = JSON.parse(text).data.viewer;
        const calendar = viewer.contributionsCollection.contributionCalendar;
        const levels = ["NONE", "FIRST_QUARTILE", "SECOND_QUARTILE", "THIRD_QUARTILE", "FOURTH_QUARTILE"];
        login = viewer.login;
        total = calendar.totalContributions;
        weeks = calendar.weeks.map(week => week.contributionDays.map(day => ({
            date: day.date,
            count: day.contributionCount,
            level: Math.max(0, levels.indexOf(day.contributionLevel))
        })));
        repositories = viewer.repositories.nodes.map(node => ({
            name: node.name,
            url: node.url,
            hidden: node.isPrivate,
            language: node.primaryLanguage?.name ?? "",
            pushed: Date.parse(node.pushedAt),
            message: node.defaultBranchRef?.target?.messageHeadline ?? ""
        }));
    }

    FileView {
        id: saved
        path: Quickshell.statePath("github.json")
        blockLoading: true
        printErrors: false
    }

    Component.onCompleted: {
        try {
            parse(saved.text());
        } catch (problem) {
            // first start
        }
    }

    Process {
        id: reader
        command: ["sh", "-c", 'command -v gh > /dev/null || { echo "Install github-cli to see this" >&2; exit 1; }; '
            + 'gh auth token > /dev/null 2>&1 || { echo "Sign in once with: gh auth login" >&2; exit 1; }; '
            + 'exec timeout 20 gh api graphql -f query="$1"', "sh", store.query]
        stdout: StdioCollector { id: answer }
        stderr: StdioCollector { id: problems }
        onExited: code => {
            try {
                if (code !== 0)
                    throw problems.text.trim().split("\n")[0] || "GitHub did not answer";
                store.parse(answer.text);
                saved.setText(answer.text);
                store.updated = Date.now();
                store.error = "";
            } catch (problem) {
                store.error = String(problem);
            }
        }
    }
    // ---------- Reading ----------
}

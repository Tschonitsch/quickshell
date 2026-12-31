// ServicesPanel.qml
// Services of systemd: search and filter them, start, stop and restart the
// selected one, choose whether it starts by itself, and read its log.

// ---------- Imports ----------
import QtQuick
import qs
import qs.settings
import qs.settings.controls
import qs.settings.panels
// ---------- Imports ----------

Column {
    // ---------- Properties ----------
    id: panel
    spacing: 12
    property string filter: "all"
    // ---------- Properties ----------

    // ---------- Store ----------
    ServiceStore {
        id: store
    }
    // ---------- Store ----------

    // ---------- Filter ----------
    readonly property var shown: {
        const words = field.text.toLowerCase().split(/\s+/).filter(word => word !== "");
        return store.services.filter(service => {
            if (panel.filter === "running" && service.sub !== "running"
                || panel.filter === "failed" && service.active !== "failed"
                || panel.filter === "enabled" && !service.startup.startsWith("enabled"))
                return false;
            const text = (service.name + " " + service.description).toLowerCase();
            return words.every(word => text.includes(word));
        });
    }
    // ---------- Filter ----------

    // ---------- List ----------
    Rectangle {
        // ---------- Properties ----------
        width: parent.width
        height: content.height + 32
        radius: Theme.corner(24)
        color: Theme.surface
        // ---------- Properties ----------

        // ---------- Content ----------
        Column {
            // ---------- Properties ----------
            id: content
            x: 16
            y: 16
            width: parent.width - 32
            spacing: 10
            // ---------- Properties ----------

            // ---------- Field ----------
            SearchField {
                id: field
                width: parent.width
                onMoved: step => table.move(step)
            }
            // ---------- Field ----------

            // ---------- Choices ----------
            Item {
                id: choices
                width: parent.width
                height: scopeChoice.height

                SettingsChoice {
                    id: scopeChoice
                    options: [{ label: "System", value: "system", icon: "\udb82\udcbb" }, { label: "User", value: "user", icon: "\udb80\udc13" }]
                    value: store.scope
                    onSelected: value => {
                        table.selectedId = "";
                        store.scope = value;
                    }
                }

                SettingsChoice {
                    anchors.right: parent.right
                    options: [
                        { label: "All", value: "all", icon: "\udb80\ude79" },
                        { label: "Running", value: "running", icon: "\udb81\udc0a" },
                        { label: "Failed", value: "failed", icon: "\udb81\uddd6" },
                        { label: "Enabled", value: "enabled", icon: "\udb80\udd2c" }
                    ]
                    value: panel.filter
                    onSelected: value => panel.filter = value
                }
            }
            // ---------- Choices ----------

            // ---------- Service Table ----------
            Item {
                width: parent.width
                // Fills the window, so the page itself does not have to scroll.
                height: Math.max(260, Window.height - 92 - field.height - choices.height
                    - actions.height - 62)

                SettingsTable {
                    id: table
                    anchors.fill: parent
                    visible: store.logUnit === ""
                    rows: panel.shown
                    sortKey: "name"
                    emptyText: store.error !== "" ? store.error
                        : store.services.length === 0 ? "Loading …" : "Nothing found"
                    onSelectedIdChanged: {
                        actions.cancel();
                        store.message = "";
                    }
                    columns: [
                        { key: "name", title: "Name", width: 290 },
                        { key: "active", title: "State", width: 160,
                          format: service => service.active + " (" + service.sub + ")" },
                        { key: "startup", title: "Startup", width: 120 },
                        { key: "description", title: "Description", width: 0 }
                    ]
                }

                // ---------- Log ----------
                Rectangle {
                    anchors.fill: parent
                    visible: store.logUnit !== ""
                    radius: Theme.corner(16)
                    color: Theme.bg

                    Flickable {
                        id: logView
                        anchors {
                            fill: parent
                            margins: 12
                        }
                        clip: true
                        boundsBehavior: Flickable.StopAtBounds
                        contentWidth: width
                        contentHeight: logText.height
                        // The newest entries are at the end.
                        onContentHeightChanged: contentY = Math.max(0, contentHeight - height)

                        SettingsText {
                            id: logText
                            width: parent.width
                            text: store.log
                            wrapMode: Text.WrapAnywhere
                            font.pixelSize: Theme.fontSizeSmall
                        }
                    }
                }
                // ---------- Log ----------
            }
            // ---------- Service Table ----------

            // ---------- Actions ----------
            SettingsActionBar {
                // ---------- Properties ----------
                id: actions
                readonly property var service: table.selectedRow
                readonly property bool usable: service !== null && !store.busy
                readonly property bool active: ["active", "activating", "reloading"].includes(service?.active)
                readonly property bool enabledAtStart: service?.startup.startsWith("enabled") ?? false
                // ---------- Properties ----------

                // ---------- Ask To ----------
                function askTo(verb, label) {
                    const service = actions.service;
                    ask(label + " " + service.name + "? Programs that need it may stop working.",
                        label, () => store.run(verb, service));
                }
                // ---------- Ask To ----------

                // ---------- Properties ----------
                text: store.busy ? "Working …"
                    : store.message !== "" ? store.message
                    : service ? service.name + ": " + service.active + " (" + service.sub + ")"
                    : panel.shown.length + " services, click one to manage it"
                // ---------- Properties ----------

                // ---------- Settings Button: Log ----------
                SettingsButton {
                    enabled: actions.service !== null
                    icon: "\udb82\udded"
                    text: "Log"
                    selected: store.logUnit !== ""
                    onClicked: {
                        if (store.logUnit !== "")
                            store.closeLog();
                        else
                            store.openLog(actions.service);
                    }
                }
                // ---------- Settings Button: Log ----------

                // ---------- Autostart Button ----------
                SettingsButton {
                    // Others, e.g. static ones, are started by something else.
                    visible: actions.enabledAtStart || actions.service?.startup === "disabled"
                    enabled: actions.usable
                    text: actions.enabledAtStart ? "Disable" : "Enable"
                    onClicked: {
                        if (actions.enabledAtStart)
                            actions.askTo("disable", "Disable");
                        else
                            store.run("enable", actions.service);
                    }
                }
                // ---------- Autostart Button ----------

                // ---------- Settings Button: Restart ----------
                SettingsButton {
                    visible: actions.active
                    enabled: actions.usable
                    text: "Restart"
                    onClicked: actions.askTo("restart", "Restart")
                }
                // ---------- Settings Button: Restart ----------

                // ---------- Start and Stop Button ----------
                SettingsButton {
                    enabled: actions.usable
                    text: actions.active ? "Stop" : "Start"
                    onClicked: {
                        if (actions.active)
                            actions.askTo("stop", "Stop");
                        else
                            store.run("start", actions.service);
                    }
                }
                // ---------- Start and Stop Button ----------
            }
            // ---------- Actions ----------
        }
        // ---------- Content ----------
    }
    // ---------- List ----------
}

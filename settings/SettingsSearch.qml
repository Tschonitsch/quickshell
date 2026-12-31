// SettingsSearch.qml
// Finds settings on all pages. The pages are not loaded for this, because many
// of them start measurements or downloads. Instead the titles, labels and
// descriptions are read from their source files, so new settings are found
// without doing anything. Keybinds come from the KeybindStore, other words for
// a page from "keywords" in SettingsRegistry.qml.

// ---------- Imports ----------
import QtQuick
import Quickshell
import Quickshell.Io
import qs.settings
import qs.settings.panels
// ---------- Imports ----------

Scope {
    // ---------- Properties ----------
    id: search
    property string query: ""
    readonly property int maximum: 50
    // ---------- Properties ----------

    // ---------- Index ----------
    // { page (index), part (index), section, text, description, keys, words }
    property var labels: []
    readonly property var entries: [...pageEntries(), ...labels, ...keybindEntries()]

    KeybindStore {
        id: keybinds
    }

    // Where the page or part with this title is
    function place(title) {
        const pages = SettingsRegistry.pages;
        for (let page = 0; page < pages.length; page++) {
            const part = SettingsRegistry.leavesOf(pages[page]).findIndex(leaf => leaf.title === title);
            if (part >= 0)
                return { page: page, part: part };
        }
        return null;
    }

    function entry(at, section, text, description = "", keys = [], more = "") {
        const page = SettingsRegistry.pages[at.page];
        return {
            page: at.page, part: at.part, section: section, text: text, description: description, keys: keys,
            name: simple(text),
            words: simple([text, description, section, page.title,
                SettingsRegistry.leavesOf(page)[at.part].title, keys.join(" "), ...more.split(" ").map(word => "\n" + word)].join(" "))
        };
    }

    function pageEntries() {
        return SettingsRegistry.leaves.map(leaf =>
            entry(place(leaf.title), "", leaf.title, "", [], leaf.keywords));
    }

    function keybindEntries() {
        const page = place("Keybinds");
        if (!page)
            return [];
        return [
            ...keybinds.binds.map(bind => entry(page, bind.group, bind.text, "", bind.keys)),
            ...keybinds.windowKeys.reduce((all, group) => [...all,
                ...group.binds.map(bind => entry(page, group.title, bind.text, "", bind.keys))], [])
        ];
    }
    // ---------- Index ----------

    // ---------- Matching ----------
    // Lower case and without accents
    function simple(text) {
        return text.toLowerCase().normalize("NFD").replace(/[\u0300-\u036f]/g, "");
    }

    // Every word has to occur. First come exactly these keys, names that start
    // with it and pages known by that word, then other matches in the name.
    readonly property var results: {
        const words = simple(query).split(/\s+/).filter(word => word !== "");
        if (words.length === 0)
            return [];
        const rank = entry => simple(entry.keys.join(" ")) === words.join(" ") ? -1
            : entry.name.startsWith(words[0]) || entry.words.includes("\n" + words[0]) ? 0
            : words.every(word => entry.name.includes(word)) ? 1 : 2;
        return entries.filter(entry => words.every(word => entry.words.includes(word)))
            .map((entry, index) => ({ entry: entry, rank: rank(entry), index: index }))
            .sort((a, b) => a.rank - b.rank || a.index - b.index)
            .slice(0, maximum).map(match => match.entry);
    }
    // ---------- Matching ----------

    // ---------- Reading the Sources ----------
    // Text between quotes; of "Searching…" : "Find devices" the usual one.
    function literal(line) {
        const texts = (line.match(/"(?:[^"\\]|\\.)*"/g) ?? []).map(text => text.slice(1, -1));
        return texts.find(text => /[A-Za-z]{2}/.test(text) && !/…$|^No |\\u/.test(text)) ?? "";
    }

    // Lines of a file from top to bottom, including the components it uses.
    function collect(files, file, page, state, result) {
        for (const line of files[file] ?? []) {
            const part = line.match(/^\s*(?:(\w+) \{|(\w+):)/);
            const type = part?.[1] ?? "";
            const text = literal(line);
            if (type !== "") {
                state.type = type;
                if (files[type] && type !== file)
                    collect(files, type, page, state, result);
            } else if (text === "") {
                continue;
            } else if (part?.[2] === "title") {
                state.section = text;
                result.push(entry(page, "", text));
            } else if (part?.[2] === "label" || (part?.[2] === "text" && state.type === "SettingsButton")) {
                result.push(entry(page, state.section, text));
            } else if (part?.[2] === "description" && result.length > 0) {
                const last = result.pop();
                result.push(entry(page, last.section, last.text, text));
            }
        }
    }

    function build(output) {
        const files = {};
        for (const line of output.split("\n")) {
            const parts = line.match(/^(?:.*\/)?(\w+)\.qml:(.*)$/);
            if (parts)
                files[parts[1]] = [...(files[parts[1]] ?? []), parts[2]];
        }
        // Which file belongs to which page
        const result = [];
        let title = "";
        for (const line of files["SettingsRegistry"] ?? []) {
            const panel = line.match(/Component \{ (\w+)/)?.[1];
            if (panel)
                collect(files, panel, place(title),
                    { section: "", type: "" }, result);
            else
                title = literal(line) || title;
        }
        const seen = new Set();
        labels = result.filter(entry => {
            const id = [entry.page, entry.part, entry.section, entry.text].join("|");
            const leaf = SettingsRegistry.leavesOf(SettingsRegistry.pages[entry.page])[entry.part];
            const known = seen.has(id) || (entry.section === "" && entry.text === leaf.title);
            seen.add(id);
            return !known;
        });
    }

    Process {
        running: true
        workingDirectory: Quickshell.shellPath("settings")
        command: ["sh", "-c", "grep -HE '^ *((title|label|description|text): |content: Component|[A-Z][A-Za-z]+ [{])' SettingsRegistry.qml panels/*.qml"]
        stdout: StdioCollector {
            onStreamFinished: search.build(text)
        }
    }
    // ---------- Reading the Sources ----------
}

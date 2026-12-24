// KeybindStore.qml
// Shortcuts of Hyprland and Quickshell. Those of Hyprland are read from the
// running Hyprland itself, so the list is always what really works. Read once
// when it is created.

import QtQuick
import Quickshell
import Quickshell.Io

Scope {
    id: store
    property var binds: []          // see parse()
    property string error: ""
    // Plain lines "hl.bind(...)" of the config. They tell which shortcuts belong
    // to Quickshell and name those without a description.
    property var sources: []

    // ---------- Keys Inside of Quickshell ----------
    // Handled by the windows themselves, so they cannot be read from anywhere.
    // Change them here as well when a window gets other keys.
    readonly property var windowKeys: [
        { title: "Launcher", binds: [
            { text: "Next app", keys: ["Down"] },
            { text: "Next app", keys: ["Tab"] },
            { text: "Previous app", keys: ["Up"] },
            { text: "Previous app", keys: ["Shift", "Tab"] },
            { text: "Start app", keys: ["Enter"] },
            { text: "Close", keys: ["Esc"] }
        ] },
        { title: "Wallpaper Switcher", binds: [
            { text: "Previous wallpaper", keys: ["Left"] },
            { text: "Previous wallpaper", keys: ["H"] },
            { text: "Next wallpaper", keys: ["Right"] },
            { text: "Next wallpaper", keys: ["L"] },
            { text: "First wallpaper", keys: ["Home"] },
            { text: "Last wallpaper", keys: ["End"] },
            { text: "Use wallpaper", keys: ["Enter"] },
            { text: "Use wallpaper", keys: ["Space"] },
            { text: "Toggle favorite", keys: ["F"] },
            { text: "Close", keys: ["Esc"] }
        ] },
        { title: "AI Chat", binds: [
            { text: "Send message", keys: ["Enter"] },
            { text: "New line", keys: ["Shift", "Enter"] },
            { text: "Go back", keys: ["Esc"] }
        ] },
        { title: "Settings and Notification Center", binds: [
            { text: "Close", keys: ["Esc"] }
        ] }
    ]

    // ---------- Groups ----------
    readonly property var groups: ["Apps", "Focus", "Windows", "Resize", "Workspaces", "Audio", "Other"]

    function groupOf(bind) {
        if (bind.key.startsWith("XF86Audio"))
            return "Audio";
        if (/workspace/i.test(bind.description))
            return "Workspaces";
        const action = bind.dispatcher.match(/\((\w+)\)/)?.[1] ?? "";
        const names = { exec_cmd: "Apps", focus: "Focus", resize: "Resize" };
        return names[action] ?? (action !== "" ? "Windows" : "Other");
    }

    // ---------- Key Names ----------
    readonly property var modifiers: [[64, "Super"], [128, "AltGr"], [4, "Ctrl"], [8, "Alt"], [1, "Shift"]]
    readonly property var keyNames: ({
        "XF86AudioRaiseVolume": "Volume Up", "XF86AudioLowerVolume": "Volume Down",
        "XF86AudioMute": "Mute", "mouse:272": "Left Mouse", "mouse:273": "Right Mouse",
        "mouse_down": "Scroll Down", "mouse_up": "Scroll Up", "TAB": "Tab"
    })

    function keysOf(bind) {
        const key = bind.key || "Code " + bind.keycode;
        return [...modifiers.filter(entry => bind.modmask & entry[0]).map(entry => entry[1]),
            keyNames[key] ?? (key.length === 1 ? key.toUpperCase() : key)];
    }

    // ---------- Descriptions ----------
    // "SUPER + SHIFT + s" as in keysOf(), to compare both.
    function sourceKeys(line) {
        const text = line.match(/hl\.bind\(\s*"([^"]+)"/)?.[1] ?? "";
        return text.toLowerCase().split("+").map(part => part.trim()).sort().join("+");
    }

    function describe(bind) {
        let text = bind.description;
        if (!text) {
            const keys = keysOf(bind).map(key => key.toLowerCase()).sort().join("+");
            const line = sources.find(entry => sourceKeys(entry) === keys) ?? "";
            const plugin = line.match(/hl\.plugin\.(\w+)\.(\w+)/);
            text = plugin ? plugin[1] + ": " + plugin[2].replace(/_/g, " ") : "No description";
        }
        return text.charAt(0).toUpperCase() + text.slice(1);
    }

    function opensQuickshell(bind) {
        return bind.description !== "" && sources.some(line =>
            /qs ipc call|scripts\/dnd\.sh/.test(line) && line.includes('"' + bind.description + '"'));
    }

    // ---------- List ----------
    // The ten shortcuts for workspace 1 to 10 become one line.
    function parse(list) {
        const result = [];
        for (const bind of list) {
            const numbered = bind.description.match(/^(.* workspace) (\d+)$/);
            if (numbered && /^\d$/.test(bind.key)) {
                const known = result.find(entry => entry.series === numbered[1]);
                if (known) {
                    known.last = numbered[2];
                    known.keys = [...known.keys.slice(0, -1), known.firstKey + " – " + bind.key];
                    known.text = known.title + " " + known.first + " – " + known.last;
                    continue;
                }
            }
            const entry = {
                text: describe(bind), keys: keysOf(bind), group: groupOf(bind),
                quickshell: opensQuickshell(bind)
            };
            if (numbered) {
                entry.series = numbered[1];
                entry.title = describe(bind).replace(/ \d+$/, "");
                entry.first = numbered[2];
                entry.firstKey = bind.key;
            }
            result.push(entry);
        }
        return result;
    }

    // ---------- Reading ----------
    Process {
        running: true
        command: ["sh", "-c", "grep -rhE '^[[:space:]]*hl\\.bind\\(' \"${XDG_CONFIG_HOME:-$HOME/.config}/hypr\" --include='*.lua'"]
        stdout: StdioCollector {
            onStreamFinished: {
                store.sources = text.split("\n").filter(line => line !== "");
                reader.running = true;
            }
        }
    }

    Process {
        id: reader
        command: ["hyprctl", "binds", "-j"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    store.binds = store.parse(JSON.parse(text));
                    store.error = "";
                } catch (problem) {
                    store.error = "Could not read the keybinds";
                    console.warn("Keybinds:", problem);
                }
            }
        }
    }
}

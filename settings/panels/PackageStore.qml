// PackageStore.qml
// Packages of pacman and the AUR: the lists, what is installed, the marked
// packages and their details. Installing and removing runs in a terminal of its
// own, which asks for the password and survives a reload of the shell.

// ---------- Imports ----------
pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
// ---------- Imports ----------

Singleton {
    // ---------- Properties ----------
    id: store

    // mode is "repo", "aur" or "remove", which lists the installed packages
    property var repo: []
    property var aur: []
    property var installed: []
    readonly property var installedSet: new Set(installed)
    property var errors: ({ repo: "", aur: "", remove: "" })
    property var marked: ({ repo: [], aur: [], remove: [] })
    property var terminal: ["kitty", "--title", "Packages", "-e"]
    // ---------- Properties ----------

    // ---------- List and Set Error ----------
    function list(mode) {
        return mode === "repo" ? repo : mode === "aur" ? aur : installed;
    }

    function setError(mode, text) {
        errors = Object.assign({}, errors, { [mode]: text });
    }
    // ---------- List and Set Error ----------

    // ---------- Lists ----------
    // Kept from the last time while they are read again.
    function load(mode) {
        refreshInstalled();
        if (mode === "repo")
            repoReader.running = true;
        else if (mode === "aur")
            aurReader.running = true;
    }

    function refreshInstalled() {
        installedReader.running = true;
    }

    function lines(text) {
        return text.split("\n").filter(line => line !== "");
    }

    Process {
        id: repoReader
        command: ["pacman", "-Slq"]
        stdout: StdioCollector { id: repoOutput }
        onExited: code => {
            store.setError("repo", code === 0 ? "" : "Cannot read the repositories");
            if (code === 0)
                store.repo = store.lines(repoOutput.text);
        }
    }

    Process {
        id: aurReader
        // Through sh, so a missing yay is reported like other failures.
        command: ["sh", "-c", "command -v yay > /dev/null || exit 127; exec yay -Slqa"]
        stdout: StdioCollector { id: aurOutput }
        onExited: code => {
            store.setError("aur", code === 0 ? "" : code === 127 ? "yay is not installed"
                : "Cannot read the AUR");
            if (code === 0)
                store.aur = store.lines(aurOutput.text);
        }
    }

    Process {
        id: installedReader
        property string last
        command: ["pacman", "-Qq"]
        stdout: StdioCollector { id: installedOutput }
        onExited: code => {
            store.setError("remove", code === 0 ? "" : "Cannot read the installed packages");
            if (code !== 0 || installedOutput.text === last)
                return;
            last = installedOutput.text;
            store.installed = store.lines(last);
            store.prune();
        }
    }
    // ---------- Lists ----------

    // ---------- Marks ----------
    function toggle(mode, name) {
        const names = marked[mode];
        setMarked(mode, names.includes(name) ? names.filter(other => other !== name) : [...names, name]);
    }

    function setMarked(mode, names) {
        marked = Object.assign({}, marked, { [mode]: names });
    }

    // Unmarks what has been installed or removed in the meantime.
    function prune() {
        const next = {
            repo: marked.repo.filter(name => !installedSet.has(name)),
            aur: marked.aur.filter(name => !installedSet.has(name)),
            remove: marked.remove.filter(name => installedSet.has(name))
        };
        if (Object.keys(next).some(mode => next[mode].length !== marked[mode].length))
            marked = next;
    }
    // ---------- Marks ----------

    // ---------- Details ----------
    property string details
    property var wanted: null       // [mode, name] while another one is read

    function show(mode, name) {
        details = "Loading …";
        wanted = [mode, name];
        if (!detailReader.running)
            readDetails();
    }

    function readDetails() {
        const [mode, name] = wanted;
        wanted = null;
        detailReader.command = [...(mode === "repo" ? ["pacman", "-Sii"]
            : mode === "aur" ? ["yay", "-Siia"] : ["pacman", "-Qi"]), "--", name];
        detailReader.running = true;
    }

    Process {
        id: detailReader
        stdout: StdioCollector { id: detailOutput }
        stderr: StdioCollector { id: detailErrors }
        onExited: code => {
            if (store.wanted)
                Qt.callLater(store.readDetails);
            else
                store.details = (code === 0 ? detailOutput.text : detailErrors.text).trim()
                    || "No information";
        }
    }
    // ---------- Details ----------

    // ---------- Removal Preview ----------
    // Everything that would be removed, including dependencies nothing else
    // needs, or why pacman refuses it.
    property var removal: []
    property string removalError
    readonly property bool previewing: previewReader.running

    function preview() {
        removal = [];
        removalError = "";
        // Without -n, pacman does not allow it here; the packages are the same.
        previewReader.command = ["pacman", "-Rs", "--print", "--print-format", "%n", "--", ...marked.remove];
        previewReader.running = true;
    }

    Process {
        id: previewReader
        stdout: StdioCollector { id: previewOutput }
        stderr: StdioCollector { id: previewErrors }
        onExited: code => {
            if (code === 0) {
                store.removal = store.lines(previewOutput.text);
                return;
            }
            // pacman explains broken dependencies on stdout, one line for each
            // package that needs a marked one.
            const reasons = store.lines(previewOutput.text + previewErrors.text)
                .map(line => line.replace(/^:: /, ""));
            store.removalError = reasons.slice(0, 2).join("; ")
                + (reasons.length > 2 ? "; and " + (reasons.length - 2) + " more" : "");
        }
    }
    // ---------- Removal Preview ----------

    // ---------- Running ----------
    function run(mode) {
        const names = marked[mode];
        if (names.length === 0)
            return;
        const program = mode === "repo" ? "sudo pacman -S --needed --noconfirm"
            : mode === "aur" ? "yay -S --needed --noconfirm" : "sudo pacman -Rns --noconfirm";
        const script = program + ' -- "$@"; code=$?; echo; '
            + '[ $code -eq 0 ] && echo "Done." || echo "Failed with code $code."; '
            + 'printf "Press Enter to close "; read -r _';
        Quickshell.execDetached([...terminal, "sh", "-c", script, "sh", ...names]);
    }
    // ---------- Running ----------
}

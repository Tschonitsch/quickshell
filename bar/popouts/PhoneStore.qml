// PhoneStore.qml
// The phone paired with KDE Connect, read once for all bars by phone.py, and
// what can be sent to it.

// ---------- Imports ----------
pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import qs.config
// ---------- Imports ----------

Singleton {
    // ---------- Properties ----------
    id: store
    property var state: ({})
    readonly property bool installed: state.installed ?? false
    readonly property bool paired: state.paired ?? false
    readonly property bool reachable: state.reachable ?? false
    readonly property string name: state.name ?? ""
    readonly property int charge: state.charge ?? -1
    readonly property bool charging: state.charging ?? false
    readonly property bool picker: state.picker ?? false        // zenity is there
    readonly property bool canMirror: state.mirror ?? false    // scrcpy is there
    property bool mirroring: false          // its window is open, see checkMirror()
    readonly property var notifications: state.notifications ?? []
    readonly property string network: state.network ?? ""       // e.g. "LTE"
    readonly property int signalStrength: state.signal ?? -1    // 0 to 4
    readonly property var media: state.media ?? null            // while a player is there
    // Said after something was sent, empty again shortly after
    property string message
    // ---------- Properties ----------

    // ---------- Send and Send Clipboard ----------
    function send(option, value, done) {
        const command = ["kdeconnect-cli", "-d", state.id, option];
        Quickshell.execDetached(value === undefined ? command : [...command, value]);
        message = done;
        forget.restart();
    }

    function sendClipboard() {
        send("--send-clipboard", undefined, "Clipboard sent");
    }
    // ---------- Send and Send Clipboard ----------

    // ---------- Properties ----------
    // The window of scrcpy, also one from before the shell was reloaded
    readonly property string mirrorProcess: "^scrcpy .*--window-title Phone mirror"
    // ---------- Properties ----------

    // ---------- Functions ----------
    function checkMirror() {
        finder.running = true;
    }

    function stopMirror() {
        Quickshell.execDetached(["pkill", "-f", mirrorProcess]);
        mirroring = false;
    }

    // Its screen in a window, see phone.py
    function mirror() {
        Quickshell.execDetached(["python3", Quickshell.shellPath("bar/popouts/phone.py"),
            "mirror", state.id]);
    }

    // Its storage in the file manager, see phone.py
    function browse() {
        Quickshell.execDetached(["python3", Quickshell.shellPath("bar/popouts/phone.py"),
            "browse", state.id]);
        message = "Opening files …";
        forget.restart();
    }

    function openMessages() {
        Quickshell.execDetached(["kdeconnect-sms", "--device", state.id]);
    }

    // "PlayPause", "Next" or "Previous"
    function control(action) {
        call("mprisremote", "mprisremote", "sendAction", "s", action);
    }

    function reply(replyId, text) {
        call("notifications", "notifications", "sendReply", "ss", replyId, text);
        message = "Reply sent";
        forget.restart();
    }

    function call(object, plugin, method, ...args) {
        Quickshell.execDetached(["busctl", "--user", "call", "org.kde.kdeconnect",
            "/modules/kdeconnect/devices/" + state.id + "/" + object,
            "org.kde.kdeconnect.device." + plugin, method, ...args]);
    }

    // Files and links that were dropped, otherwise the dropped text
    function sendDrop(urls, text) {
        for (const url of urls)
            send("--share", url.toString(), urls.length > 1 ? urls.length + " files sent" : "File sent");
        if (urls.length === 0 && text)
            send("--share-text", text, "Text sent");
    }

    // The dialog stays when the panel closes, so it is not a child of it.
    function chooseFiles() {
        Quickshell.execDetached(["sh", "-c",
            'zenity --file-selection --multiple --separator="\n" --title="Send to phone" | '
            + 'while IFS= read -r file; do kdeconnect-cli -d "$1" --share "$file"; done',
            "sh", state.id]);
    }

    function dismiss(id) {
        call("notifications/" + id, "notifications.notification", "dismiss");
    }

    // Looks for the phone in the network again
    function search() {
        Quickshell.execDetached(["kdeconnect-cli", "--refresh"]);
    }
    // ---------- Functions ----------

    // ---------- Finder ----------
    Process {
        id: finder
        command: ["pgrep", "-f", store.mirrorProcess]
        onExited: code => store.mirroring = code === 0
    }
    // ---------- Finder ----------

    // ---------- Forget ----------
    Timer {
        id: forget
        interval: 2500
        onTriggered: store.message = ""
    }
    // ---------- Forget ----------

    // ---------- Reader ----------
    Process {
        id: reader
        running: Config.bar.enabled
        command: ["python3", Quickshell.shellPath("bar/popouts/phone.py")]
        stdout: SplitParser {
            onRead: line => {
                try {
                    store.state = JSON.parse(line);
                } catch (problem) {
                    console.warn("Phone: " + problem);
                }
            }
        }
    }
    // ---------- Reader ----------
}

// BrightnessService.qml
// Reads and sets monitor brightness. Each screen uses the tool that fits it:
//   brightnessctl   backlight of the kernel, e.g. of a laptop
//   ddcutil         external monitors over DDC/CI (VCP code 0x10)
// Only one of them has to be installed. Every screen gets its own display
// object, matched by connector name (e.g. DP-1) because I2C bus numbers can
// change.

// ---------- Imports ----------
pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
// ---------- Imports ----------

Singleton {
    // ---------- Properties ----------
    id: root

    // Connector name -> I2C bus number, e.g. { "DP-1": "11" }
    property var buses: ({})
    // Connector name -> device of brightnessctl, e.g. { "eDP-1": "intel_backlight" }
    property var backlights: ({})

    property bool busesRead: false
    property bool backlightsRead: false
    readonly property bool nothingFound: busesRead && backlightsRead
        && Object.keys(buses).length + Object.keys(backlights).length === 0
    // ---------- Properties ----------

    // ---------- On Nothing Found Changed ----------
    onNothingFoundChanged: {
        if (nothingFound)
            console.warn("Brightness: no controllable monitor, is ddcutil or brightnessctl installed?");
    }
    // ---------- On Nothing Found Changed ----------

    // ---------- Display Lookup ----------
    function displayFor(screenName) {
        const list = displays.instances;
        for (let i = 0; i < list.length; i++) {
            if (list[i].name === screenName)
                return list[i];
        }
        return null;
    }
    // ---------- Display Lookup ----------

    // ---------- Monitor Detection ----------
    function parseDetect(output) {
        const found = {};
        let bus = "";
        for (const line of output.split("\n")) {
            // Every new block starts without indentation ("Display 1", ...).
            if (/^\S/.test(line))
                bus = "";
            const busMatch = line.match(/I2C bus:\s*\/dev\/i2c-(\d+)/);
            if (busMatch)
                bus = busMatch[1];
            const connectorMatch = line.match(/DRM[ _]connector:\s*card\d+-(\S+)/);
            if (connectorMatch && bus !== "")
                found[connectorMatch[1]] = bus;
        }
        return found;
    }

    // Built-in screens
    function isInternal(name) {
        return /^(eDP|LVDS|DSI)/.test(name);
    }

    function parseBacklights(output) {
        const found = {};
        const unnamed = [];
        for (const line of output.split("\n")) {
            const [connector, device] = line.split(" ");
            if (!device)
                continue;
            if (connector === "-")
                unnamed.push(device);
            else
                found[connector] = device;
        }
        // Devices without a connector belong to the built-in screen.
        const internal = Quickshell.screens.find(screen => isInternal(screen.name))?.name;
        if (internal && !found[internal] && unnamed.length > 0)
            found[internal] = unnamed[0];
        return found;
    }

    function detect() {
        ddcDetector.running = true;
        backlightDetector.running = true;
    }

    Component.onCompleted: detect()

    Process {
        id: ddcDetector
        command: ["sh", "-c", "command -v ddcutil > /dev/null && exec ddcutil detect --brief"]
        stdout: StdioCollector {
            onStreamFinished: {
                root.buses = root.parseDetect(text);
                root.busesRead = true;
            }
        }
    }

    Process {
        id: backlightDetector
        command: ["sh", Quickshell.shellPath("brightness/backlights.sh")]
        stdout: StdioCollector {
            onStreamFinished: {
                root.backlights = root.parseBacklights(text);
                root.backlightsRead = true;
            }
        }
    }

    // After plugging a monitor in or out, wait until it is ready.
    Timer {
        id: redetectTimer
        interval: 2000
        onTriggered: root.detect()
    }

    Connections {
        target: Quickshell
        function onScreensChanged() {
            redetectTimer.restart();
        }
    }
    // ---------- Monitor Detection ----------

    // ---------- Display Objects ----------
    Variants {
        // ---------- Properties ----------
        id: displays
        model: Quickshell.screens
        // ---------- Properties ----------

        // ---------- Display ----------
        Scope {
            // ---------- Properties ----------
            id: display
            required property var modelData

            readonly property string name: modelData ? modelData.name : ""
            readonly property string bus: root.buses[name] ?? ""
            readonly property string backlight: root.backlights[name] ?? ""
            readonly property bool dimmable: backlight !== "" || bus !== ""

            property int percent: -1    // -1 = not read yet
            property int maximum: 100   // raw maximum of the monitor
            property int pending: -1    // -1 = nothing to send
            // ---------- Properties ----------

            // ---------- Handlers ----------
            // Later, once dimmable is up to date as well
            onBusChanged: Qt.callLater(refresh)
            onBacklightChanged: Qt.callLater(refresh)
            // ---------- Handlers ----------

            // ---------- Commands ----------
            function readCommand() {
                return backlight !== ""
                    ? ["brightnessctl", "--machine-readable", "--class=backlight",
                       "--device=" + backlight, "info"]
                    : ["ddcutil", "--bus", bus, "getvcp", "10", "--brief"];
            }

            function writeCommand(raw) {
                // At 0 a backlight can be off completely, so 1 is the minimum.
                return backlight !== ""
                    ? ["brightnessctl", "--quiet", "--class=backlight",
                       "--device=" + backlight, "set", String(Math.max(1, raw))]
                    : ["ddcutil", "--bus", bus, "--noverify", "setvcp", "10", String(raw)];
            }

            // Returns [current, maximum] or null.
            function parseValue(output) {
                // brightnessctl: "<device>,<class>,<current>,<percent>%,<maximum>"
                // ddcutil:       "VCP 10 C <current> <maximum>"
                const match = output.match(/^[^,]+,[^,]+,(\d+),\d+%,(\d+)/)
                    ?? output.match(/VCP 10 C (\d+) (\d+)/);
                return match && Number(match[2]) > 0 ? [Number(match[1]), Number(match[2])] : null;
            }
            // ---------- Commands ----------

            // ---------- Read ----------
            function refresh() {
                if (!dimmable || reader.running || writer.running || pending >= 0)
                    return;
                // Set here instead of a binding, which could be stale when the tool changes.
                reader.command = readCommand();
                reader.running = true;
            }
            // ---------- Read ----------

            // ---------- Write ----------
            function setPercent(value) {
                if (!dimmable)
                    return;
                percent = Math.max(0, Math.min(100, Math.round(value)));
                pending = percent;
                // start() instead of restart(): keeps sending while dragging.
                sendTimer.start();
            }

            function flush() {
                // If a write is still running, onExited sends the latest value.
                if (writer.running || pending < 0 || !dimmable)
                    return;
                const raw = Math.round(pending * maximum / 100);
                pending = -1;
                writer.command = writeCommand(raw);
                writer.running = true;
            }

            Timer {
                id: sendTimer
                interval: 100
                onTriggered: display.flush()
            }
            // ---------- Write ----------

            // ---------- Processes ----------
            Process {
                id: reader
                stdout: StdioCollector {
                    onStreamFinished: {
                        const value = display.parseValue(text);
                        if (!value) {
                            console.warn("Brightness: cannot read " + display.name);
                            return;
                        }
                        // A newer user input takes precedence.
                        if (display.pending >= 0 || writer.running)
                            return;
                        display.maximum = value[1];
                        display.percent = Math.round(value[0] * 100 / display.maximum);
                    }
                }
            }

            Process {
                id: writer
                onExited: exitCode => {
                    if (exitCode !== 0)
                        console.warn("Brightness: cannot set " + display.name
                            + ", " + writer.command[0] + " exit code " + exitCode);
                    if (display.pending >= 0)
                        Qt.callLater(display.flush);
                    else if (exitCode !== 0)
                        Qt.callLater(display.refresh);
                }
            }
            // ---------- Processes ----------
        }
        // ---------- Display ----------
    }
    // ---------- Display Objects ----------
}

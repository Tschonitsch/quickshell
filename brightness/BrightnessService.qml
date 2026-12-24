// BrightnessService.qml
// Reads and sets monitor brightness over DDC/CI (ddcutil, VCP code 0x10).
// Every screen gets its own display object, matched by connector name
// (e.g. DP-1) because I2C bus numbers can change.

pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    // Connector name -> I2C bus number, e.g. { "DP-1": "11" }
    property var buses: ({})

    // ---------- Display Lookup ----------
    function displayFor(screenName) {
        const list = displays.instances;
        for (let i = 0; i < list.length; i++) {
            if (list[i].name === screenName)
                return list[i];
        }
        return null;
    }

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

    Process {
        id: detector
        command: ["ddcutil", "detect", "--brief"]
        running: true
        stdout: StdioCollector {
            onStreamFinished: {
                root.buses = root.parseDetect(text);
                if (Object.keys(root.buses).length === 0)
                    console.warn("Brightness: ddcutil found no controllable monitor");
            }
        }
    }

    // After plugging a monitor in or out, wait until it is ready.
    Timer {
        id: redetectTimer
        interval: 2000
        onTriggered: detector.running = true
    }

    Connections {
        target: Quickshell
        function onScreensChanged() {
            redetectTimer.restart();
        }
    }

    // ---------- Display Objects ----------
    Variants {
        id: displays
        model: Quickshell.screens

        Scope {
            id: display
            required property var modelData

            readonly property string name: modelData ? modelData.name : ""
            readonly property string bus: root.buses[name] ?? ""

            property int percent: -1    // -1 = not read yet
            property int maximum: 100   // raw maximum of the monitor
            property int pending: -1    // -1 = nothing to send

            onBusChanged: refresh()

            // ---------- Read ----------
            function refresh() {
                if (bus === "" || reader.running || writer.running || pending >= 0)
                    return;
                // Set here instead of a binding, which could be stale when the bus changes.
                reader.command = ["ddcutil", "--bus", bus, "getvcp", "10", "--brief"];
                reader.running = true;
            }

            // ---------- Write ----------
            function setPercent(value) {
                if (bus === "")
                    return;
                percent = Math.max(0, Math.min(100, Math.round(value)));
                pending = percent;
                // start() instead of restart(): keeps sending while dragging.
                sendTimer.start();
            }

            function flush() {
                // If a write is still running, onExited sends the latest value.
                if (writer.running || pending < 0 || bus === "")
                    return;
                const raw = Math.round(pending * maximum / 100);
                pending = -1;
                writer.command = ["ddcutil", "--bus", bus, "--noverify",
                                  "setvcp", "10", String(raw)];
                writer.running = true;
            }

            Timer {
                id: sendTimer
                interval: 100
                onTriggered: display.flush()
            }

            // ---------- Processes ----------
            Process {
                id: reader
                stdout: StdioCollector {
                    onStreamFinished: {
                        // Expected: "VCP 10 C <current> <maximum>"
                        const match = text.match(/VCP 10 C (\d+) (\d+)/);
                        if (!match || Number(match[2]) <= 0) {
                            console.warn("Brightness: cannot read " + display.name);
                            return;
                        }
                        // A newer user input takes precedence.
                        if (display.pending >= 0 || writer.running)
                            return;
                        display.maximum = Number(match[2]);
                        display.percent = Math.round(Number(match[1]) * 100 / display.maximum);
                    }
                }
            }

            Process {
                id: writer
                onExited: exitCode => {
                    if (exitCode !== 0)
                        console.warn("Brightness: cannot set " + display.name
                            + ", ddcutil exit code " + exitCode);
                    if (display.pending >= 0)
                        Qt.callLater(display.flush);
                    else if (exitCode !== 0)
                        Qt.callLater(display.refresh);
                }
            }
        }
    }
}

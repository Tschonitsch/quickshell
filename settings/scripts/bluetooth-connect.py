#!/usr/bin/env python3
"""Pairs or connects one Bluetooth device and answers BlueZ while doing so.

BlueZ asks an "agent" to allow a pairing and the services of devices that are
not trusted yet. Quickshell has none, so BlueZ rejects those requests. This
script runs bluetoothctl, which is an agent, for as long as one action takes.

    bluetooth-connect.py pair|connect /org/bluez/hci0/dev_XX_XX_XX_XX_XX_XX

Prints lines: "show <what to do on the device>", "ok" or "error <reason>".
"""

# ---------- Imports ----------
import os
import pty
import re
import select
import signal
import subprocess
import sys
import time
# ---------- Imports ----------

# ---------- Constants ----------
# Colors and cursor movements of the bluetoothctl prompt
NOISE = re.compile(r"\x1b\[[0-9;?]*[A-Za-z]|[\x01\x02]")

# Parts of the answers of BlueZ, the first match wins
REASONS = [
    ("page-timeout", "Device does not answer. Is it on and in range?"),
    ("ConnectionAttemptFailed", "Device does not answer. Put it into pairing mode."),
    ("profile-unavailable", "No matching service. Is the sound server running?"),
    ("key-missing", "The device lost the pairing. Forget it and pair again."),
    ("br-connection-busy", "Device is busy. Try again in a moment."),
    ("InProgress", "Device is busy. Try again in a moment."),
    ("refused", "The device refused. It may be connected elsewhere."),
    ("AuthenticationFailed", "Pairing failed. Put the device into pairing mode again."),
    ("AuthenticationRejected", "The device rejected the pairing."),
    ("AuthenticationCanceled", "Pairing was cancelled."),
    ("AuthenticationTimeout", "No confirmation from the device in time."),
    ("NotReady", "Bluetooth is off or blocked."),
    ("not available", "Device is gone. Search again."),
]
# ---------- Constants ----------


# ---------- Failed ----------
class Failed(Exception):
    pass
# ---------- Failed ----------


# ---------- Control ----------
class Control:
    """One bluetoothctl session. It needs a terminal to answer line by line."""

    # ---------- Init ----------
    def __init__(self):
        master, slave = pty.openpty()
        self.process = subprocess.Popen(
            ["bluetoothctl", "--agent", "KeyboardDisplay"],
            stdin=slave, stdout=slave, stderr=slave, close_fds=True)
        os.close(slave)
        self.terminal = master
        self.text = ""
        self.needs_code = False
    # ---------- Init ----------

    # ---------- Send ----------
    def send(self, line):
        os.write(self.terminal, (line + "\n").encode())
    # ---------- Send ----------

    # ---------- Read ----------
    def read(self, seconds):
        if not select.select([self.terminal], [], [], seconds)[0]:
            return
        data = os.read(self.terminal, 4096)
        if not data:
            raise Failed("bluetoothctl ended")
        self.text += NOISE.sub("", data.decode(errors="replace"))
        self.answer()
    # ---------- Read ----------

    # ---------- Answer ----------
    # Questions of BlueZ, they stay open without a line break.
    def answer(self):
        questions = [
            (r"(?:Confirm passkey (\d+)|Accept pairing|Authorize service \S+) \(yes/no\):", "yes"),
            (r"Enter PIN code:", "0000"),       # what old devices mostly expect
            (r"Enter passkey \([^)]*\):", None),
            (r"\[agent\] (?:PIN code|Passkey): (\d+)", ""),
        ]
        for pattern, reply in questions:
            while match := re.search(pattern, self.text):
                self.text = self.text[:match.start()] + self.text[match.end():]
                if reply is None:
                    self.needs_code = True
                    self.send("no")
                elif reply == "":
                    say("show", f"Type {match[1]} on the device, then Enter")
                else:
                    if match.lastindex:
                        say("show", f"Confirm {match[1]} on the device")
                    self.send(reply)
    # ---------- Answer ----------

    # ---------- Wait ----------
    def wait(self, good, bad=None, seconds=60):
        """Waits for one of the two answers and returns the good one."""
        end = time.monotonic() + seconds
        while time.monotonic() < end:
            if match := re.search(good, self.text):
                self.text = self.text[match.end():]
                return match[0]
            if bad and (match := re.search(rf"(?:{bad})[^\r\n]*[\r\n]", self.text)):
                raise Failed(match[0].strip())
            self.read(0.2)
        raise Failed("No answer in time")
    # ---------- Wait ----------

    # ---------- Run Command ----------
    def run(self, command, good, bad=None, seconds=60):
        self.text = ""
        self.send(command)
        return self.wait(good, bad, seconds)
    # ---------- Run Command ----------

    # ---------- Close ----------
    def close(self):
        self.send("quit")
        try:
            self.process.wait(2)
        except subprocess.TimeoutExpired:
            self.process.kill()
    # ---------- Close ----------
# ---------- Control ----------


# ---------- Reason for ----------
def reason_for(text, needs_code):
    if needs_code:
        return "The device wants a code typed here. Pair it with bluetui."
    return next((reason for part, reason in REASONS if part in text),
                text.split(": ", 1)[-1])
# ---------- Reason for ----------


# ---------- Main ----------
def main(kind, address):
    shown = subprocess.run(["bluetoothctl", "show"], capture_output=True,
                           text=True, timeout=10).stdout
    was_pairable = "Pairable: yes" in shown
    control = Control()
    paired = kind == "connect"
    pairing = False
    try:
        control.wait("Agent registered", "Failed to register agent", 10)
        # Requests for services go to the default agent only.
        control.run("default-agent", "Default agent request successful",
                    "Failed to request default agent", 10)
        if not paired:
            control.run("pairable on", "pairable on succeeded", "Failed to set", 10)
            pairing = True
            control.run(f"pair {address}", "Pairing successful|AlreadyExists",
                        r"Failed to pair|Device \S+ not available")
            pairing = False
            paired = True
        # Trusted devices may reconnect by themselves later.
        control.run(f"trust {address}", "trust succeeded",
                    r"Failed to set|Device \S+ not available", 10)
        control.run(f"connect {address}", "Connection successful|AlreadyConnected",
                    r"Failed to connect|Device \S+ not available")
        say("ok")
        # Some devices ask for further services shortly afterwards.
        end = time.monotonic() + 3
        while time.monotonic() < end:
            control.read(0.2)
    except Failed as error:
        print(error, file=sys.stderr)
        reason = reason_for(str(error), control.needs_code)
        if kind == "pair" and paired:
            reason = "Paired, but not connected: " + reason
        say("error", reason)
        return 1
    finally:
        if pairing:
            control.send(f"cancel-pairing {address}")
        if kind == "pair" and not was_pairable:
            control.send("pairable off")
        control.close()
    return 0
# ---------- Main ----------


# ---------- Say ----------
def say(*words):
    print(*words, flush=True)
# ---------- Say ----------


# ---------- Start ----------
if __name__ == "__main__":
    if len(sys.argv) != 3 or sys.argv[1] not in ("pair", "connect"):
        sys.exit("usage: bluetooth-connect.py pair|connect <device path>")
    # Cancelling runs the clean-up above.
    signal.signal(signal.SIGTERM, lambda *_: sys.exit(1))
    sys.exit(main(sys.argv[1], sys.argv[2].rsplit("dev_", 1)[-1].replace("_", ":")))
# ---------- Start ----------

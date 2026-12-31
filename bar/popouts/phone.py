#!/usr/bin/env python3
"""State of the phone paired with KDE Connect, one JSON line per change.
With "browse <id>" it opens the files of the phone instead, with "mirror <id>"
it shows its screen with scrcpy.

Runs until it is stopped, see PhoneStore.qml. It reads over D-Bus with busctl
and waits for signals with gdbus, so no Python packages are needed.
"""

# ---------- Imports ----------
import ctypes
import json
import select
import shutil
import signal
import subprocess
import sys
import time
# ---------- Imports ----------

# ---------- Constants ----------
SERVICE = "org.kde.kdeconnect"
ROOT = "/modules/kdeconnect"
# ---------- Constants ----------


# ---------- Call ----------
def call(path, interface, method, *args, timeout=5):
    """Answer of a D-Bus method, or None if it fails."""
    try:
        answer = subprocess.run(
            ["busctl", "--user", "--json=short", "call", SERVICE, path, interface, method, *args],
            capture_output=True, text=True, timeout=timeout)
        return json.loads(answer.stdout)["data"][0] if answer.returncode == 0 else None
    except (OSError, ValueError, KeyError, IndexError, subprocess.TimeoutExpired):
        return None
# ---------- Call ----------


# ---------- Properties ----------
def properties(path, interface):
    values = call(path, "org.freedesktop.DBus.Properties", "GetAll", "s", interface)
    return {name: value["data"] for name, value in (values or {}).items()}
# ---------- Properties ----------


# ---------- Devices ----------
def devices():
    """All paired devices as (path, properties)."""
    found = []
    for device in call(ROOT, SERVICE + ".daemon", "devices", "bb", "false", "true") or []:
        path = f"{ROOT}/devices/{device}"
        found.append((path, dict(properties(path, SERVICE + ".device"), id=device)))
    return found
# ---------- Devices ----------


# ---------- Notifications ----------
def notifications(path):
    interface = SERVICE + ".device.notifications"
    found = []
    ids = call(path + "/notifications", interface, "activeNotifications") or []
    # The ids count up, so the newest is the highest.
    for number in sorted(ids, key=lambda value: (len(value), value), reverse=True):
        one = properties(f"{path}/notifications/{number}", interface + ".notification")
        if not one:
            continue
        found.append({
            "id": number,
            "app": one.get("appName", ""),
            "title": one.get("title", ""),
            "text": one.get("text", "") or one.get("ticker", ""),
            "icon": one.get("iconPath", ""),
            "dismissable": one.get("dismissable", False),
            "replyId": one.get("replyId", ""),
        })
    return found
# ---------- Notifications ----------


# ---------- Media ----------
def media(path):
    """What plays on the phone, or None without a player."""
    player = properties(path + "/mprisremote", SERVICE + ".device.mprisremote")
    if not player.get("playerList"):
        return None
    return {
        "player": player.get("player", ""),
        "title": player.get("title", ""),
        "artist": player.get("artist", ""),
        "playing": player.get("isPlaying", False),
    }
# ---------- Media ----------


# ---------- Browse ----------
def browse(device):
    """Mounts the storage of the phone and opens it in the file manager."""
    path = f"{ROOT}/devices/{device}/sftp"
    interface = SERVICE + ".device.sftp"

    def failed(reason):
        subprocess.run(["notify-send", "Phone files", reason])

    if not shutil.which("sshfs"):
        return failed("Install sshfs first: sudo pacman -S sshfs")
    if not call(path, interface, "mountAndWait", timeout=30):
        return failed(call(path, interface, "getMountError")
                      or "Allow the access to files in the KDE Connect app.")
    # The storage the phone allows, else the place it is mounted at
    folders = list(call(path, interface, "getDirectories") or {})
    folder = folders[0] if folders else call(path, interface, "mountPoint")
    opener = "dolphin" if shutil.which("dolphin") else "xdg-open"
    subprocess.Popen([opener, folder], start_new_session=True)
# ---------- Browse ----------


# ---------- Adb devices ----------
def adb_devices():
    """Devices adb can use, and whether one still waits to be allowed."""
    answer = subprocess.run(["adb", "devices"], capture_output=True, text=True, timeout=10)
    entries = [line.split() for line in answer.stdout.splitlines()[1:]]
    ready = [entry[0] for entry in entries if entry[1:] == ["device"]]
    return ready, any(entry[1:] == ["unauthorized"] for entry in entries)
# ---------- Adb devices ----------


# ---------- Adb ----------
def adb(*args, timeout=10):
    """What an adb command says, empty if it takes too long."""
    try:
        return subprocess.run(["adb", *args], capture_output=True, text=True,
                              timeout=timeout).stdout
    except subprocess.TimeoutExpired:
        return ""
# ---------- Adb ----------


# ---------- Wireless ----------
def wireless(kind, addresses):
    """Where the phone offers wireless debugging: "connect", or "pairing" while
    it shows a pairing code."""
    for line in adb("mdns", "services").splitlines():
        parts = line.split()
        if (len(parts) == 3 and f"_adb-tls-{kind}." in parts[1]
                and parts[2].rsplit(":", 1)[0] in addresses):
            return parts[2]
    return None
# ---------- Wireless ----------


# ---------- Pair ----------
def pair(address):
    """Asks for the code the phone shows. Needed once for wireless debugging."""
    answer = subprocess.run(
        ["zenity", "--entry", "--title=Pair the phone",
         "--text=Code shown on the phone:"], capture_output=True, text=True)
    code = answer.stdout.strip()
    if answer.returncode != 0 or not code:
        return False
    return "Successfully paired" in adb("pair", address, code, timeout=20)
# ---------- Pair ----------


# ---------- Connect ----------
def connect(device):
    """Name adb uses for the phone, over USB or the network. None if it cannot
    be reached, after saying why."""
    def failed(reason):
        subprocess.run(["notify-send", "--expire-time=20000", "Phone screen", reason])

    if not shutil.which("scrcpy"):
        return failed("Install scrcpy first: sudo pacman -S scrcpy")
    addresses = properties(f"{ROOT}/devices/{device}", SERVICE + ".device").get(
        "reachableAddresses", [])
    ready, waiting = adb_devices()
    # A cable is the fastest, so it comes first.
    serials = [serial for serial in ready if ":" not in serial and "._tcp" not in serial]
    serials += [serial for serial in ready
                if any(serial.startswith(address + ":") for address in addresses)]
    serials += ready
    if not serials:
        # Without a cable: wireless debugging, paired once
        offered = wireless("pairing", addresses)
        if offered and shutil.which("zenity") and not pair(offered):
            return failed("Pairing did not work. Open the pairing code on the phone "
                          "again and retry.")
        offered = wireless("connect", addresses)
        if offered:
            adb("connect", offered)
        serials, waiting = adb_devices()
    if not serials:
        if waiting:
            return failed("Allow USB debugging in the question on the phone.")
        if wireless("connect", addresses):
            return failed("Pair once: on the phone open Wireless debugging, tap "
                          "\"Pair device with pairing code\" and click Mirror again "
                          "while the code is shown.")
        return failed("Plug the phone in with a data cable, or turn on Wireless "
                      "debugging in its developer options.")
    return serials[0]
# ---------- Connect ----------


# ---------- Mirror ----------
def mirror(device):
    """Shows the screen of the phone in a window."""
    serial = connect(device)
    if not serial:
        return
    result = subprocess.run(["scrcpy", "--serial", serial, "--window-title", "Phone mirror"],
                            capture_output=True, text=True)
    if result.returncode > 0:       # below 0: stopped on purpose
        errors = [line for line in (result.stdout + result.stderr).splitlines()
                  if "ERROR" in line]
        subprocess.run(["notify-send", "Phone screen",
                        errors[0] if errors else "scrcpy could not show the phone."])
# ---------- Mirror ----------


# ---------- State ----------
def state():
    result = {
        "installed": shutil.which("kdeconnect-cli") is not None,
        "picker": shutil.which("zenity") is not None,
        "mirror": shutil.which("scrcpy") is not None,
        "paired": False,
        "reachable": False,
        "id": "",
        "name": "",
        "charge": -1,
        "charging": False,
        "network": "",
        "signal": -1,
        "media": None,
        "notifications": [],
    }
    if not result["installed"]:
        return result
    # Phones first, and of those the one that is there.
    paired = sorted(devices(), key=lambda entry: (
        not entry[1].get("isReachable", False), entry[1].get("type") != "phone"))
    if not paired:
        return result
    path, device = paired[0]
    result.update(paired=True, id=device["id"], name=device.get("name", ""),
                  reachable=device.get("isReachable", False))
    if result["reachable"]:
        battery = properties(path + "/battery", SERVICE + ".device.battery")
        mobile = properties(path + "/connectivity_report",
                            SERVICE + ".device.connectivity_report")
        result.update(network=mobile.get("cellularNetworkType", ""),
                      signal=mobile.get("cellularNetworkStrength", -1),
                      media=media(path),
                      charge=battery.get("charge", -1),
                      charging=battery.get("isCharging", False),
                      notifications=notifications(path))
    return result
# ---------- State ----------


# ---------- With parent ----------
def with_parent():
    """In the child: it also ends when this script is killed (PR_SET_PDEATHSIG)."""
    ctypes.CDLL(None).prctl(1, signal.SIGTERM)
# ---------- With parent ----------


# ---------- Main ----------
def main():
    # Stopped by the shell: "finally" below still ends gdbus.
    signal.signal(signal.SIGTERM, lambda *_: sys.exit(0))
    last = None
    there = ""

    def report():
        nonlocal last, there
        now = state()
        # The phone only says what it plays when it is asked once.
        found = now["id"] if now["reachable"] else ""
        if found and found != there:
            call(f"{ROOT}/devices/{found}/mprisremote",
                 SERVICE + ".device.mprisremote", "requestPlayerList")
        there = found
        line = json.dumps(now)
        if line != last:
            last = line
            print(line, flush=True)

    report()
    if not shutil.which("kdeconnect-cli"):
        return
    monitor = subprocess.Popen(["gdbus", "monitor", "--session", "--dest", SERVICE],
                               stdout=subprocess.PIPE, preexec_fn=with_parent)
    try:
        while monitor.poll() is None:
            # Also now and then without a signal, in case one is missed.
            if select.select([monitor.stdout], [], [], 60)[0]:
                # Many signals come together, so they are read as one.
                time.sleep(0.3)
                while select.select([monitor.stdout], [], [], 0)[0]:
                    if not monitor.stdout.read1(65536):
                        return
            report()
    finally:
        monitor.terminate()
# ---------- Main ----------


# ---------- Start ----------
if __name__ == "__main__":
    try:
        if sys.argv[1:2] == ["browse"]:
            browse(sys.argv[2])
        elif sys.argv[1:2] == ["mirror"]:
            mirror(sys.argv[2])
        else:
            main()
    except (BrokenPipeError, KeyboardInterrupt):
        pass
# ---------- Start ----------

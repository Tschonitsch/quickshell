#!/usr/bin/env python3
"""Focuses the window of a media player.

    open-player.py <bus name> <song title> <desktop entry>

The process behind the bus name or one of its parents owns the window. MPD has
none, there rmpc is shown or started. Exits with 1 when nothing was found.
"""

# ---------- Imports ----------
import json
import subprocess
import sys
from pathlib import Path
# ---------- Imports ----------


# ---------- Processes ----------
def parents(pid):
    """The process itself, then its parents."""
    while pid > 1:
        yield pid
        try:
            # The name in brackets may contain spaces.
            pid = int(Path(f"/proc/{pid}/stat").read_text().rsplit(")", 1)[1].split()[1])
        except (OSError, ValueError, IndexError):
            return


def owner(bus_name):
    answer = subprocess.run(
        ["busctl", "--user", "call", "org.freedesktop.DBus", "/org/freedesktop/DBus", "org.freedesktop.DBus",
         "GetConnectionUnixProcessID", "s", bus_name], capture_output=True, text=True, timeout=5).stdout.split()
    return [int(answer[1])] if len(answer) == 2 else []


def named(name):
    found = []
    for file in Path("/proc").glob("[0-9]*/comm"):
        try:
            if file.read_text().strip() == name:
                found.append(int(file.parent.name))
        except OSError:
            continue
    return found
# ---------- Processes ----------


# ---------- Windows ----------
def find_window(windows, pids, title, entry):
    matches = []
    for pid in pids:
        for parent in parents(pid):
            matches = [window for window in windows if window["pid"] == parent]
            if matches:
                break
        if matches:
            break
    if not matches and entry:
        matches = [window for window in windows
                   if entry.lower() in (window["class"].lower(), window["initialClass"].lower())]
    # A browser with several windows shows the title of the song in one of them.
    matches.sort(key=lambda window: (not (title and title in window["title"]), window["focusHistoryID"]))
    return matches[0] if matches else None
# ---------- Windows ----------


# ---------- Main ----------
def main():
    bus_name, title, entry = sys.argv[1:4]
    windows = json.loads(subprocess.run(["hyprctl", "clients", "-j"],
                                        capture_output=True, text=True, timeout=5).stdout)
    is_mpd = bus_name.endswith(".mpd")
    window = find_window(windows, named("rmpc") if is_mpd else owner(bus_name), title, "" if is_mpd else entry)
    if window:
        subprocess.run(["hyprctl", "dispatch",
                        f"hl.dsp.focus({{ window = 'address:{window['address']}' }})"], capture_output=True, timeout=5)
    elif is_mpd:
        subprocess.Popen(["kitty", "--title", "rmpc", "rmpc"], start_new_session=True,
                         stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    else:
        sys.exit(1)
# ---------- Main ----------


# ---------- Start ----------
if __name__ == "__main__":
    main()
# ---------- Start ----------

#!/usr/bin/env python3
"""Prints the seconds of the running HyprCapture recording, -1 for none.

One line whenever the number changes. The plugin answers every connection to its
socket with one line of JSON and closes it, so it is asked again and again.

After a recording it also moves the files that the plugin leaves next to the
video to the trash. There is no setting for them.
"""

# ---------- Imports ----------
import json
import os
import socket
import subprocess
import time
from pathlib import Path
# ---------- Imports ----------

# ---------- Constants ----------
PATH = os.path.join(os.environ.get("XDG_RUNTIME_DIR", ""), "hyprcapture/recording.sock")
LOG = ".audio.jsonl"
TOGETHER = 1_000_000    # microseconds, a dropped start is that close to the real one
# ---------- Constants ----------


# ---------- Ask ----------
def ask():
    with socket.socket(socket.AF_UNIX) as client:
        client.settimeout(1)
        client.connect(PATH)
        with client.makefile() as answer:
            return json.loads(answer.readline())
# ---------- Ask ----------


# ---------- Leftovers ----------
def events(log):
    """Times of the events in a sound log by name."""
    lines = [json.loads(line) for line in log.read_text().splitlines() if line]
    return {line["event"]: line["monotonicUs"] for line in lines}


def leftovers(folder):
    """Logs of videos that have their sound, and the dropped starts next to them.

    Everything else stays: it may be the only copy of a sound that could not be
    added to its video.
    """
    found, starts = [], []
    for log in folder.glob("[!.]*" + LOG):
        video = Path(str(log).removesuffix(LOG))
        times = events(log)
        if "finalize_success" in times and video.exists():
            found.append(log)
            starts.append(times["capture_start"])
    for log in folder.glob(".hyprcapture-sound-*" + LOG):
        times = events(log)
        if "finalize_start" in times or "capture_stop" not in times:
            continue
        if any(abs(start - times["capture_start"]) < TOGETHER for start in starts):
            found.append(log)
            sound = Path(str(log).removesuffix(LOG))
            if sound.is_dir():
                found.append(sound)
    return found


def tidy(folder):
    try:
        found = leftovers(folder)
        if found:
            subprocess.run(["gio", "trash", "--", *found], check=False)
    except (OSError, ValueError, KeyError):
        pass                        # they only stay where they are
# ---------- Leftovers ----------


# ---------- State ----------
def main():
    last = None
    folder = None                   # of the recording that is not finished yet
    while True:
        pause = 1
        now = -1
        try:
            state = ask()
            if state["active"]:
                now = state["elapsedMs"] // 1000
            if state["output"]:
                folder = Path(state["output"]).parent
            elif folder and state["phase"] == "inactive":
                tidy(folder)
                folder = None
        except FileNotFoundError:   # the plugin is not loaded
            pause = 30
        except (OSError, ValueError, KeyError):
            pass
        if now != last:
            print(now, flush=True)
            last = now
        time.sleep(pause)
# ---------- State ----------


# ---------- Start ----------
if __name__ == "__main__":
    main()
# ---------- Start ----------

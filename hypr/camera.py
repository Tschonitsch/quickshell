#!/usr/bin/env python3
"""Prints 1 while a program has a camera open, 0 otherwise.

One line whenever that changes. Most programs open /dev/video* themselves, past
PipeWire, so the open files of all processes are looked at.
"""

# ---------- Imports ----------
import glob
import os
import time
# ---------- Imports ----------

# ---------- Constants ----------
# They hold cameras open to offer them, not to film.
SERVERS = {"pipewire", "wireplumber"}
# ---------- Constants ----------


# ---------- Films ----------
def films(process):
    try:
        with open(process + "/comm") as name:
            if name.read().strip() in SERVERS:
                return False
        with os.scandir(process + "/fd") as files:
            return any(os.readlink(file.path).startswith("/dev/video") for file in files)
    except OSError:             # gone, or of another user
        return False
# ---------- Films ----------


# ---------- Main ----------
def main():
    last = None
    while True:
        used = bool(glob.glob("/dev/video*")) and any(map(films, glob.glob("/proc/[0-9]*")))
        if used != last:
            print(int(used), flush=True)
            last = used
        time.sleep(2)
# ---------- Main ----------


# ---------- Start ----------
if __name__ == "__main__":
    main()
# ---------- Start ----------

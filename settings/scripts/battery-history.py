#!/usr/bin/env python3
"""Prints the charge of all batteries during the last days as JSON.

UPower records it by itself, also for mice and keyboards. Output:
    { "<native path>": { "slots": [80, 78, null, ...],   percent, oldest first
                         "charged": 1798189973,          seconds, 0 if unknown
                         "left": 172800 } }              seconds, 0 if unknown
"""

# ---------- Imports ----------
import json
import subprocess
import time
# ---------- Imports ----------

# ---------- Constants ----------
SERVICE = "org.freedesktop.UPower"
DAYS = 7
SLOTS = 56                      # three hours each
CHARGING = (1, 4)               # states of UPower: charging, fully charged
MINIMUM_SPAN = 6 * 3600         # shorter times say nothing about the use
MINIMUM_DROP = 3                # percent
# ---------- Constants ----------


# ---------- UPower ----------
def call(path, interface, method, *arguments):
    answer = subprocess.run(
        ["busctl", "--json=short", "call", SERVICE, path, interface, method, *arguments],
        capture_output=True, text=True, timeout=5, check=True)
    return json.loads(answer.stdout)["data"][0]


def native_path(path):
    answer = call(path, "org.freedesktop.DBus.Properties", "Get",
                  "ss", SERVICE + ".Device", "NativePath")
    return answer["data"]


def history(path):
    """Oldest first: [(time, percent, state)]. State 0 marks gaps."""
    points = call(path, SERVICE + ".Device", "GetHistory",
                  "suu", "charge", str(DAYS * 86400), "1000")
    return sorted((moment, float(percent), state) for moment, percent, state in points if state != 0)
# ---------- UPower ----------


# ---------- Evaluation ----------
def slots(points, now):
    """Charge at the end of every slot, None before the first record."""
    length = DAYS * 86400 / SLOTS
    start = now - DAYS * 86400
    result = []
    current = None
    position = 0
    for slot in range(1, SLOTS + 1):
        while position < len(points) and points[position][0] <= start + slot * length:
            current = points[position][1]
            position += 1
        result.append(current)
    return result


def last_charged(points):
    return max((moment for moment, _, state in points if state in CHARGING), default=0)


def time_left(points):
    """Goes on like since the last time it was charged."""
    if not points or points[-1][2] in CHARGING:
        return 0
    charged = last_charged(points)
    used = [point for point in points if point[0] > charged]
    if not used:
        return 0
    span = used[-1][0] - used[0][0]
    drop = used[0][1] - used[-1][1]
    if span < MINIMUM_SPAN or drop < MINIMUM_DROP:
        return 0
    return round(used[-1][1] * span / drop)


def main():
    now = time.time()
    result = {}
    for path in call("/org/freedesktop/UPower", SERVICE, "EnumerateDevices"):
        try:
            points = history(path)
            if points:
                result[native_path(path)] = {
                    "slots": slots(points, now),
                    "charged": last_charged(points),
                    "left": time_left(points),
                }
        except (subprocess.SubprocessError, KeyError, ValueError):
            continue            # e.g. disconnected in the meantime
    print(json.dumps(result))
# ---------- Evaluation ----------


# ---------- Start ----------
if __name__ == "__main__":
    try:
        main()
    except (OSError, subprocess.SubprocessError, KeyError, ValueError):
        print("{}")
# ---------- Start ----------

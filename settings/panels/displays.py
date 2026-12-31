#!/usr/bin/env python3
"""Changes monitors in the Lua config of Hyprland.

    displays.py lua  '{"DP-1": {"mode": "2560x1440@144", ...}}'    prints the hl.monitor() calls
    displays.py save '{"DP-1": {"scale": 1.25}}'                   writes them to monitors.lua

Only the given values change. Everything else in a call (bitdepth, cm, ...), comments
and the rest of the file stay. The version before is kept as monitors.lua.bak.

The file may be anywhere in the Hyprland config, see find_file().
"""

# ---------- Imports ----------
import json
import os
import re
import shutil
import subprocess
import sys
from pathlib import Path
# ---------- Imports ----------

# ---------- Constants ----------
CONFIG = Path(os.environ.get("HYPR_CONFIG")
              or Path(os.environ.get("XDG_CONFIG_HOME") or Path.home() / ".config") / "hypr")
KEYS = ("mode", "position", "scale", "transform", "disabled")
VALUE = r'("[^"\n]*"|\'[^\'\n]*\'|[-\w.]+)'
# ---------- Constants ----------


# ---------- Lua ----------
def to_lua(value):
    if isinstance(value, bool):
        return "true" if value else "false"
    if isinstance(value, (int, float)):
        return f"{value:g}" if isinstance(value, int) else f"{value:.6f}".rstrip("0").rstrip(".")
    if not re.fullmatch(r"[\w.@:+ -]+", value):
        raise ValueError("unexpected value " + repr(value))
    return f'"{value}"'


def hide_comments(text):
    """Comments become spaces, so positions stay the same."""
    return re.sub(r'"[^"\n]*"|\'[^\'\n]*\'|--[^\n]*',
                  lambda part: " " * len(part[0]) if part[0].startswith("--") else part[0], text)


def find_call(text, output):
    """Start and end of the last hl.monitor({ ... }) for this output."""
    code = hide_comments(text)
    found = None
    for call in re.finditer(r"hl\.monitor\(\s*\{[^{}]*\}\s*\)", code):
        name = re.search(r"\boutput\s*=\s*" + VALUE, call[0])
        if name and name[1][1:-1] == output:
            found = call.span()
    return found
# ---------- Lua ----------


# ---------- File ----------
def find_file():
    """monitors.lua, or else the only other file that sets up monitors."""
    usual = CONFIG / "monitors.lua"
    if usual.is_file():
        return usual
    found = [path for path in sorted(CONFIG.rglob("*.lua"))
             if re.search(r"\bhl\.monitor\(", hide_comments(path.read_text(errors="replace")))]
    if len(found) == 1:
        return found[0]
    if not found:
        sys.exit("No file with hl.monitor() found in " + str(CONFIG))
    sys.exit("Several files set up monitors: " + ", ".join(str(path.relative_to(CONFIG)) for path in found))


def change_call(call, values, live):
    for key in KEYS:
        if key not in values:
            continue
        code = hide_comments(call)
        old = re.search(r"\b" + key + r"\s*=\s*" + VALUE, code)
        if old:
            call = call[:old.start(1)] + to_lua(values[key]) + call[old.end(1):]
        elif live or values[key] is not False:
            # A running Hyprland keeps "disabled" until it is told otherwise.
            # Right behind the output, there is always one
            output = re.search(r"([ \t]*)\boutput\s*=\s*" + VALUE, code)
            call = call[:output.end()] + ",\n" + (output[1] or "\t") + key + " = " + to_lua(values[key]) \
                + call[output.end():]
    return call
# ---------- File ----------


# ---------- Main ----------
def main():
    action, monitors = sys.argv[1], json.loads(sys.argv[2])
    file = find_file()
    text = file.read_text()
    calls = []
    for output, values in monitors.items():
        span = find_call(text, output)
        old = text[span[0]:span[1]] if span else "hl.monitor({\n\toutput = " + to_lua(output) + ",\n})"
        new = change_call(old, values, action == "lua")
        calls.append(new)
        text = text[:span[0]] + new + text[span[1]:] if span else text.rstrip("\n") + "\n\n" + new + "\n"

    if action == "lua":
        print("\n".join(calls))
        return
    # ---------- Save ----------
    target = file.resolve()
    draft = target.with_name(target.name + ".new")
    draft.write_text(text)
    if shutil.which("luac"):
        check = subprocess.run(["luac", "-p", str(draft)], capture_output=True, text=True)
        if check.returncode:
            draft.unlink()
            sys.exit(file.name + " would be broken: " + check.stderr.strip())
    shutil.copymode(target, draft)
    shutil.copy2(target, target.with_name(target.name + ".bak"))
    draft.replace(target)
    # ---------- Save ----------
# ---------- Main ----------


# ---------- Start ----------
if __name__ == "__main__":
    main()
# ---------- Start ----------

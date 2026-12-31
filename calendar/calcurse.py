#!/usr/bin/env python3
"""Reads and changes the data of calcurse for the shell.

  list                     appointments, events and notes as JSON
  add DAY TEXT             "9:30 Dentist", "9:30-10:15 Dentist" or "Holiday", with
                           "until 30.12." at the end every day up to then
  add-todo TEXT
  toggle-todo HASH
  reorder HASH...          open notes in this order, the first is the most important
  edit HASH OLD NEW        new text, for a single appointment also a new time
  remove HASH              appointment, event or note; a repeated one as a whole
  remind                   notification for the next appointment, run by the
                           daemon of calcurse (notification.command)

Set CALCURSE_DIR to use other data than those of calcurse itself.
"""

# ---------- Imports ----------
import datetime
import json
import os
import re
import signal
import subprocess
import sys
import tempfile
# ---------- Imports ----------

# ---------- Constants ----------
SEP = "\x1f"
DAYS_BACK, DAYS_AHEAD = 800, 1600
# ---------- Constants ----------


# ---------- Data dir ----------
def data_dir():
    if os.environ.get("CALCURSE_DIR"):
        return os.environ["CALCURSE_DIR"]
    old = os.path.expanduser("~/.calcurse")
    if os.path.isdir(old):
        return old
    share = os.environ.get("XDG_DATA_HOME") or os.path.expanduser("~/.local/share")
    return os.path.join(share, "calcurse")
# ---------- Data dir ----------


# ---------- Calcurse ----------
def calcurse(*arguments):
    # With -D calcurse would also look for its configuration there.
    other = ["-D", data_dir()] if os.environ.get("CALCURSE_DIR") else []
    result = subprocess.run(["calcurse", *other, *arguments],
                            capture_output=True, text=True, timeout=20)
    if result.returncode != 0:
        raise RuntimeError(result.stderr.strip() or "calcurse failed")
    return result.stdout
# ---------- Calcurse ----------


# ---------- Read ----------
def show():
    start = datetime.date.today() - datetime.timedelta(days=DAYS_BACK)
    timed = SEP.join(["%(start:%Y-%m-%d)", "%(start:%H:%M)", "%(end:%H:%M)", "%(hash)", "%m"]) + "\n"
    whole = SEP.join(["%(hash)", "%m"]) + "\n"
    # Completed notes have a negative priority, which only the raw line tells.
    output = calcurse(
        "--read-only", "-Q", "--input-datefmt", "4", "--output-datefmt", "%Y-%m-%d",
        "--from", start.isoformat(), "--days", str(DAYS_BACK + DAYS_AHEAD),
        "--format-apt", "A" + SEP + timed, "--format-recur-apt", "RA" + SEP + timed,
        "--format-event", "E" + SEP + whole, "--format-recur-event", "RE" + SEP + whole,
        "--format-todo", "T" + SEP + "%(hash)" + SEP + "%m" + SEP + "%(raw)")

    days, todos, day = {}, [], None
    for line in output.split("\n"):
        if re.fullmatch(r"\d{4}-\d\d-\d\d:", line):
            day = line[:-1]
            continue
        kind, *parts = line.split(SEP)
        if kind == "T" and len(parts) == 3:
            todos.append({"hash": parts[0], "text": parts[1], "done": parts[2].startswith("[-"),
                          "raw": parts[2]})
        elif kind in ("A", "RA") and len(parts) == 5 and day:
            # The later days of a long one have no start of their own.
            begins = kind == "RA" or parts[0] == day
            days.setdefault(day, []).append({
                "time": parts[1] if begins else "", "end": parts[2],
                "hash": parts[3], "text": parts[4], "repeats": kind == "RA"})
        elif kind in ("E", "RE") and len(parts) == 2 and day:
            days.setdefault(day, []).append({
                "time": "", "end": "", "hash": parts[0], "text": parts[1], "repeats": kind == "RE"})
    for entries in days.values():
        entries.sort(key=lambda entry: entry["time"])
    # calcurse puts notes of the same priority in alphabetical order. The shell
    # keeps the order of the file, so more than nine can be dragged around too.
    lines = todo_lines()
    todos.sort(key=lambda todo: (todo["done"], *place(lines, todo.pop("raw"))))
    print(json.dumps({"days": days, "todos": todos}, ensure_ascii=False))


def todo_lines():
    try:
        with open(os.path.join(data_dir(), "todo"), encoding="utf-8") as file:
            return file.read().splitlines()
    except FileNotFoundError:
        return []


def place(lines, raw):
    """Priority (1 is the highest, none comes last) and line of a note."""
    match = re.match(r"\[-?(\d+)\]", raw)
    priority = int(match[1]) if match else 0
    return priority or 10, lines.index(raw) if raw in lines else len(lines)
# ---------- Read ----------


# ---------- Write ----------
def clean(text):
    # One line, and nothing calcurse would take for a repetition or a note file
    return " ".join(text.split()).lstrip("{>! ")


def rewrite(name, change):
    """Replaces a data file in one step, so calcurse never sees half of it."""
    path = os.path.realpath(os.path.join(data_dir(), name))
    os.makedirs(os.path.dirname(path), mode=0o700, exist_ok=True)
    try:
        with open(path, encoding="utf-8") as file:
            lines = file.read().splitlines()
        mode = os.stat(path).st_mode & 0o777
    except FileNotFoundError:
        lines, mode = [], 0o600
    lines = change(lines)
    handle, temporary = tempfile.mkstemp(dir=os.path.dirname(path), prefix="." + name)
    try:
        with os.fdopen(handle, "w", encoding="utf-8") as file:
            file.write("".join(line + "\n" for line in lines))
        os.chmod(temporary, mode)
        os.replace(temporary, path)
    except BaseException:
        os.unlink(temporary)
        raise
    tell_daemon()


def tell_daemon():
    """The daemon of calcurse only reads the data again when it is told to."""
    try:
        with open(os.path.join(data_dir(), ".daemon.pid"), encoding="utf-8") as file:
            pid = int(file.read())
        with open(f"/proc/{pid}/comm", encoding="utf-8") as file:
            if file.read().strip() == "calcurse":
                os.kill(pid, signal.SIGUSR1)
    except (OSError, ValueError):
        pass        # not running


def timed(day, text):
    """Start, end and text of "9:30 Dentist", None if it begins with no time."""
    match = re.match(r"\s*(\d{1,2}):(\d\d)(?:\s*[-–]\s*(\d{1,2}):(\d\d))?\s+(\S.*)", text)
    if not match:
        return None
    hour, minute, end_hour, end_minute, text = match.groups()
    if max(int(hour), int(end_hour or 0)) > 23 or max(int(minute), int(end_minute or 0)) > 59:
        raise ValueError("There is no such time")
    start = datetime.datetime.combine(day, datetime.time(int(hour), int(minute)))
    end = start + datetime.timedelta(hours=1)
    if end_hour:
        end = datetime.datetime.combine(day, datetime.time(int(end_hour), int(end_minute)))
        if end <= start:
            end += datetime.timedelta(days=1)
    return start, end, text


def until(day, text):
    """Text and last day of "Holiday until 30.12.", None for a single day."""
    match = re.match(r"(.*\S)\s+until\s+(?:(\d{4})-(\d\d?)-(\d\d?)|(\d\d?)\.(\d\d?)(?:\.(\d{4})?)?)\s*$",
                     text, re.IGNORECASE)
    if not match:
        return text, None
    text, year, month, date, short_date, short_month, short_year = match.groups()
    try:
        last = datetime.date(int(year or short_year or day.year),
                             int(month or short_month), int(date or short_date))
        # Without a year it is the next such date.
        if not (year or short_year) and last < day:
            last = last.replace(year=day.year + 1)
    except ValueError:
        raise ValueError("There is no such date") from None
    if last < day:
        raise ValueError("The end is before the start")
    return text, last if last > day else None


def add(day, text):
    day = datetime.date.fromisoformat(day)
    text, last = until(day, text)
    # For calcurse an entry on several days is one that repeats daily.
    daily = f" {{1D -> {last:%m/%d/%Y}}}" if last else ""
    found = timed(day, text)
    if found:
        start, end, text = found
        line = f"{start:%m/%d/%Y @ %H:%M} -> {end:%m/%d/%Y @ %H:%M}{daily}{' ' if daily else ''}|{clean(text)}"
    else:
        line = f"{day:%m/%d/%Y} [1]{daily} {clean(text)}"
    if clean(text):
        rewrite("apts", lambda lines: lines + [line])


def add_todo(text):
    if clean(text):
        rewrite("todo", lambda lines: ["[0] " + clean(text)] + lines)


def toggle_todo(hash_):
    wanted = calcurse("--read-only", "-G", "--filter-type", "todo",
                      "--filter-hash", hash_).split("\n")[0]

    def change(lines):
        if not wanted or wanted not in lines:
            raise RuntimeError("Note not found")
        index = lines.index(wanted)
        priority, rest = wanted[1:].split("]", 1)
        priority = priority[1:] if priority.startswith("-") else "-" + priority
        lines[index] = "[" + priority + "]" + rest
        return lines

    rewrite("todo", change)


def reorder(*hashes):
    """Numbers the notes 1 to 9 in the given order, all further ones get 9."""
    output = calcurse("--read-only", "-Q", "--filter-type", "todo",
                      "--format-todo", "T" + SEP + "%(hash)" + SEP + "%(raw)")
    raw = dict(line.split(SEP)[1:] for line in output.split("\n") if line.startswith("T" + SEP))
    if any(hash_ not in raw for hash_ in hashes):
        raise RuntimeError("Note not found")
    wanted = [raw[hash_] for hash_ in hashes]

    def change(lines):
        if any(line not in lines for line in wanted):
            raise RuntimeError("Note not found")
        for line in wanted:
            lines.remove(line)
        return [f"[{min(number, 9)}]" + line.split("]", 1)[1]
                for number, line in enumerate(wanted, 1)] + lines

    rewrite("todo", change)


def edit(hash_, old, new):
    """Changes the line in place, so repetition and attached note stay."""
    for name, kind in (("todo", "todo"), ("apts", "cal")):
        wanted = calcurse("--read-only", "-G", "--filter-type", kind,
                          "--filter-hash", hash_).split("\n")[0]
        if wanted:
            break
    if not wanted or not wanted.endswith(old):
        raise RuntimeError("Entry not found")
    head = wanted[:len(wanted) - len(old)]

    # Only a single one can get another time.
    date = re.match(r"(\d\d/\d\d/\d{4}) (@ (\d\d:\d\d) -> \S+ @ (\d\d:\d\d)|\[\d+\])", head)
    found = None
    if name == "apts" and date and "{" not in head:
        day = datetime.datetime.strptime(date[1], "%m/%d/%Y").date()
        found = timed(day, new)
    if found:
        start, end, new = found
        # Unchanged times keep the old ones, which may span several days.
        if (f"{start:%H:%M}", f"{end:%H:%M}") != (date[3], date[4]):
            rest = head[date.end():]
            if not date[3]:
                rest = rest.strip() + " |" if rest.strip() else "|"
            head = f"{start:%m/%d/%Y @ %H:%M} -> {end:%m/%d/%Y @ %H:%M}{rest}"
    if not clean(new):
        return

    def change(lines):
        if wanted not in lines:
            raise RuntimeError("Entry not found")
        lines[lines.index(wanted)] = head + clean(new)
        return lines

    rewrite(name, change)


def remove(hash_):
    calcurse("-P", "--filter-hash", hash_)
    tell_daemon()
# ---------- Write ----------


# ---------- Remind ----------
def clock(text):
    """"14:05" in the time format of the shell, see config.json."""
    try:
        with open(os.path.join(os.path.dirname(__file__), "..", "config.json")) as file:
            half = json.load(file)["appearance"]["hour12"]
    except (OSError, ValueError, KeyError):
        half = False
    if not half:
        return text
    hours, minutes = map(int, text.split(":"))
    return f"{hours % 12 or 12}:{minutes:02} {'AM' if hours < 12 else 'PM'}"


def remind():
    now = datetime.datetime.now()
    form = SEP.join(["%(start:%Y-%m-%d %H:%M)", "%(end:%H:%M)", "%m"]) + "\n"
    output = calcurse("--read-only", "-Q", "--filter-type", "apt", "--input-datefmt", "4",
                      "--from", now.date().isoformat(), "--days", "2",
                      "--format-apt", form, "--format-recur-apt", form)
    coming = set()                      # one past midnight is listed on both days
    for line in output.split("\n"):
        parts = line.split(SEP)
        if len(parts) == 3:
            start = datetime.datetime.strptime(parts[0], "%Y-%m-%d %H:%M")
            if start > now:
                coming.add((start, parts[1], parts[2]))
    # Several can start at the same time.
    for start, end, text in sorted(coming):
        if start != min(coming)[0]:
            break
        minutes = max(1, round((start - now).total_seconds() / 60))
        subprocess.run(["notify-send", "-a", "Calendar", "-i", "x-office-calendar", "--", text,
                        f"In {minutes} minute{'s' * (minutes != 1)}, {clock(start.strftime('%H:%M'))}–{clock(end)}"],
                       timeout=10)
# ---------- Remind ----------


# ---------- Start ----------
if __name__ == "__main__":
    try:
        {"list": show, "add": add, "add-todo": add_todo, "toggle-todo": toggle_todo,
         "reorder": reorder,
         "edit": edit,
         "remove": remove, "remind": remind}[sys.argv[1]](*sys.argv[2:])
    except (RuntimeError, ValueError, OSError, subprocess.SubprocessError) as problem:
        sys.exit(str(problem))
# ---------- Start ----------

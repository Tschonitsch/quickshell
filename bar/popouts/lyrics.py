#!/usr/bin/env python3
"""Finds the lyrics of a song and prints them as JSON.

Input, one JSON object as the first argument:
    title, artist, album, duration (seconds), mpd (bool), online (bool)
Output:
    { "source": "...", "synced": [{ "time": 12.3, "text": "..." }], "plain": "..." }

Order: .lrc and .txt next to the file MPD plays, lyrics inside of that file, then
lrclib.net, a free database without an account. Only title, artist, album and
length are sent there. Its answers are kept in ~/.cache/quickshell/lyrics.
"""

# ---------- Imports ----------
import hashlib
import json
import os
import re
import subprocess
import sys
import time
import urllib.error
import urllib.parse
import urllib.request
from pathlib import Path
# ---------- Imports ----------

# ---------- Constants ----------
API = "https://lrclib.net/api/"
CACHE = Path(os.environ.get("XDG_CACHE_HOME") or Path.home() / ".cache") / "quickshell/lyrics"
RETRY_AFTER = 7 * 24 * 3600     # songs without lyrics are asked for again later
# ---------- Constants ----------


# ---------- LRC Format ----------
def parse_lrc(text):
    """Lines "[01:02.34]text", also with several times in front."""
    offset = 0.0
    lines = []
    for line in text.splitlines():
        tag = re.match(r"\s*\[offset:\s*([+-]?\d+)\s*\]", line, re.I)
        if tag:
            offset = int(tag[1]) / 1000
            continue
        times = re.match(r"\s*((?:\[\d+:\d+(?:[.:]\d+)?\]\s*)+)(.*)", line)
        if not times:
            continue
        # Some files also have times for single words: <01:02.34>
        words = re.sub(r"<\d+:\d+(?:[.:]\d+)?>", "", times[2]).strip()
        for minutes, seconds, part in re.findall(r"\[(\d+):(\d+)(?:[.:](\d+))?\]", times[1]):
            lines.append((int(minutes) * 60 + int(seconds) + float("0." + (part or "0")), words))
    # A positive offset shows the lines earlier.
    return [{"time": max(0.0, round(at - offset, 2)), "text": words}
            for at, words in sorted(lines, key=lambda entry: entry[0])]


def result(text, source):
    synced = parse_lrc(text)
    return {"source": source, "synced": synced, "plain": "" if synced else text.strip()}
# ---------- LRC Format ----------


# ---------- Local Files ----------
def music_directory():
    for path in (Path.home() / ".config/mpd/mpd.conf", Path.home() / ".mpdconf", Path("/etc/mpd.conf")):
        try:
            match = re.search(r'^\s*music_directory\s+"([^"]+)"', path.read_text(), re.M)
        except OSError:
            continue
        if match:
            return Path(match[1]).expanduser()
    return None


def from_file(song):
    lyrics = {ending: song.with_suffix(ending) for ending in (".lrc", ".txt")}
    for path in lyrics.values():
        try:
            text = path.read_text(encoding="utf-8-sig", errors="replace")
        except OSError:
            continue
        if text.strip():
            return result(text, path.suffix + " file")
    return None


def from_tags(song):
    try:
        output = subprocess.run(
            ["ffprobe", "-v", "error", "-show_entries", "format_tags:stream_tags", "-of", "json", str(song)],
            capture_output=True, text=True, timeout=5).stdout
        data = json.loads(output)
    except (OSError, ValueError, subprocess.SubprocessError):
        return None
    for part in [data.get("format", {}), *data.get("streams", [])]:
        for name, value in part.get("tags", {}).items():
            if "lyrics" in name.lower() and value.strip():
                return result(value, "Song file")
    return None


def from_mpd():
    directory = music_directory()
    if not directory:
        return None
    try:
        name = subprocess.run(["mpc", "-f", "%file%", "current"],
                              capture_output=True, text=True, timeout=5).stdout.strip()
    except (OSError, subprocess.SubprocessError):
        return None
    if not name or "://" in name:
        return None
    song = directory / name
    return from_file(song) or from_tags(song)
# ---------- Local Files ----------


# ---------- lrclib.net ----------
def ask(path, **values):
    query = urllib.parse.urlencode({key: value for key, value in values.items() if value})
    request = urllib.request.Request(API + path + "?" + query, headers={"User-Agent": "quickshell-lyrics/1.0"})
    try:
        with urllib.request.urlopen(request, timeout=10) as answer:
            return json.load(answer)
    except urllib.error.HTTPError as error:
        if error.code == 404:
            return None
        raise


def from_internet(song):
    title, artist = song["title"], song["artist"]
    length = round(song.get("duration") or 0)
    key = hashlib.sha256(json.dumps([title, artist, song.get("album"), length]).encode()).hexdigest()
    file = CACHE / (key + ".json")
    try:
        known = json.loads(file.read_text())
        if known["found"] or time.time() - file.stat().st_mtime < RETRY_AFTER:
            return known["found"]
    except (OSError, ValueError, KeyError):
        pass

    entry = ask("get", track_name=title, artist_name=artist, album_name=song.get("album"), duration=length)
    if not entry:
        # Other releases: without "(feat. ...)" and "- Remastered", similar length
        simple = re.sub(r"\s*[(\[](feat|ft|with)\b.*?[)\]]|\s+-\s+.*(remaster|version|edit).*$", "", title, flags=re.I)
        for name in dict.fromkeys([artist, re.split(r"[;,]", artist)[0].strip()]):
            matches = [match for match in ask("search", track_name=simple, artist_name=name) or []
                       if not length or abs((match.get("duration") or 0) - length) <= 3]
            matches.sort(key=lambda match: not match.get("syncedLyrics"))
            if matches:
                entry = matches[0]
                break

    found = None
    if entry and entry.get("instrumental"):
        found = {"source": "lrclib.net", "synced": [], "plain": "Instrumental"}
    elif entry and (entry.get("syncedLyrics") or entry.get("plainLyrics")):
        found = result(entry.get("syncedLyrics") or entry["plainLyrics"], "lrclib.net")
    CACHE.mkdir(parents=True, exist_ok=True)
    file.write_text(json.dumps({"found": found}))
    return found
# ---------- lrclib.net ----------


# ---------- Main ----------
def main():
    song = json.loads(sys.argv[1])
    answer = from_mpd() if song.get("mpd") else None
    error = ""
    if not answer and song.get("online") and song.get("title") and song.get("artist"):
        try:
            answer = from_internet(song)
        except (OSError, ValueError):
            error = "lrclib.net cannot be reached"
    print(json.dumps(answer or {"source": "", "synced": [], "plain": "", "error": error}))
# ---------- Main ----------


# ---------- Start ----------
if __name__ == "__main__":
    main()
# ---------- Start ----------

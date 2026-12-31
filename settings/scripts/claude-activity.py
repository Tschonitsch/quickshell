#!/usr/bin/env python3
"""Sums up the token counts of Claude Code sessions on this computer.

Reads only the counters, model names and times in ~/.claude/projects and prints
JSON: {"days": [{"date", "requests", "input", "cached", "output"}, ...],
"models": {name: output}}, for the last seven days, oldest first.
"""

# ---------- Imports ----------
import json
import os
import time
from datetime import datetime, timedelta
from pathlib import Path
# ---------- Imports ----------

DAYS = 7

# ---------- Collect ----------
today = datetime.now().date()
days = {
    str(today - timedelta(days=age)): {"requests": 0, "input": 0, "cached": 0, "output": 0}
    for age in reversed(range(DAYS))
}
requests = {}  # one answer is logged in several lines, the last one counts
root = Path(os.environ.get("CLAUDE_CONFIG_DIR", Path.home() / ".claude")) / "projects"
oldest = time.time() - (DAYS + 1) * 86400

for path in root.rglob("*.jsonl"):
    try:
        if path.stat().st_mtime < oldest:
            continue
        with path.open(encoding="utf-8", errors="replace") as lines:
            for line in lines:
                if '"usage"' not in line or '"assistant"' not in line:
                    continue
                try:
                    entry = json.loads(line)
                    message = entry["message"]
                    if entry.get("type") != "assistant" or message["model"] == "<synthetic>":
                        continue
                    moment = datetime.fromisoformat(entry["timestamp"].replace("Z", "+00:00"))
                    requests[message["id"]] = (str(moment.astimezone().date()), message["model"], message["usage"])
                except (ValueError, KeyError, TypeError):
                    continue
    except OSError:
        continue
# ---------- Collect ----------

# ---------- Sum Up ----------
models = {}
for date, model, usage in requests.values():
    if date not in days:
        continue
    day = days[date]
    output = usage.get("output_tokens") or 0
    day["requests"] += 1
    day["input"] += (usage.get("input_tokens") or 0) + (usage.get("cache_creation_input_tokens") or 0)
    day["cached"] += usage.get("cache_read_input_tokens") or 0
    day["output"] += output
    models[model] = models.get(model, 0) + output

print(json.dumps({"days": [{"date": date, **day} for date, day in days.items()], "models": models}))
# ---------- Sum Up ----------

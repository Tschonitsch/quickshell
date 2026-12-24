#!/usr/bin/env python3
"""Backend of the AI chat: talks to Claude Code and Ollama.

    chat.py models   prints the available models as one JSON line
    chat.py chat     reads one JSON line {model, effort, messages} from stdin
                     and prints the answer as JSON lines:
                     {"type": "thinking" | "text" | "error" | "done", "text"}

Claude runs through the installed "claude" command with its own login. No login
data is read here. It gets no tools, so it can neither read files nor run
commands.
"""

import json
import os
import shutil
import signal
import subprocess
import sys
import tempfile
import urllib.error
import urllib.request

# ---------- Options ----------
OLLAMA = "http://127.0.0.1:11434"
CLAUDE_MODELS = [("sonnet", "Claude Sonnet"), ("opus", "Claude Opus"), ("haiku", "Claude Haiku")]
SYSTEM_PROMPT = (
    "You are a helpful assistant in a small chat panel on a Linux desktop. "
    "Answer in the language of the user, briefly and precisely, in Markdown. "
    "You have no tools and no access to files or the internet."
)
EFFORTS = ("low", "medium", "high")


# ---------- Output ----------
def emit(kind, text=""):
    print(json.dumps({"type": kind, "text": text}), flush=True)


# ---------- Claude Code ----------
def find_claude():
    return shutil.which("claude") or shutil.which(
        "claude", path=os.path.expanduser("~/.local/bin"))


def as_prompt(messages):
    """The whole chat as one prompt, because every answer is a new process."""
    if len(messages) == 1:
        return messages[0]["content"]
    names = {"user": "User", "assistant": "Assistant"}
    history = "\n\n".join(
        f"{names[message['role']]}: {message['content']}" for message in messages[:-1])
    return (f"<conversation_so_far>\n{history}\n</conversation_so_far>\n\n"
            f"Reply only to this new message:\n{messages[-1]['content']}")


def chat_claude(model, effort, messages):
    program = find_claude()
    if not program:
        raise RuntimeError("The claude command was not found.")
    command = [
        program, "-p", "--model", model, "--effort", effort,
        "--safe-mode", "--tools", "", "--strict-mcp-config",
        "--no-session-persistence", "--system-prompt", SYSTEM_PROMPT,
        "--output-format", "stream-json", "--include-partial-messages", "--verbose",
    ]
    # An empty folder, so no project files end up in the context.
    with tempfile.TemporaryDirectory(prefix="quickshell-ai-") as folder, \
            tempfile.TemporaryFile("w+") as errors:
        process = subprocess.Popen(command, cwd=folder, text=True, stderr=errors,
                                   stdin=subprocess.PIPE, stdout=subprocess.PIPE)
        try:
            process.stdin.write(as_prompt(messages))
            process.stdin.close()
            finished = False
            for line in process.stdout:
                try:
                    entry = json.loads(line)
                except ValueError:
                    continue
                if entry.get("type") == "stream_event":
                    delta = entry["event"].get("delta", {})
                    if delta.get("type") == "text_delta":
                        emit("text", delta["text"])
                    elif delta.get("type") == "thinking_delta":
                        emit("thinking")
                elif entry.get("type") == "result":
                    finished = True
                    if entry.get("is_error"):
                        raise RuntimeError(entry.get("result") or "Claude reported an error.")
            process.wait()
            if not finished:
                errors.seek(0)
                raise RuntimeError(errors.read().strip()[-500:] or "Claude ended without an answer.")
        finally:
            if process.poll() is None:
                process.terminate()
                process.wait()


# ---------- Ollama ----------
def ollama(path, payload=None, timeout=5):
    data = None if payload is None else json.dumps(payload).encode()
    request = urllib.request.Request(
        OLLAMA + path, data=data, headers={"Content-Type": "application/json"})
    return urllib.request.urlopen(request, timeout=timeout)


def error_text(error):
    """The message from {"error": "..."}, or whatever the server sent."""
    body = error.read().decode(errors="replace")
    try:
        return json.loads(body)["error"]
    except (ValueError, KeyError, TypeError):
        return body[:500]


def can_think(model):
    with ollama("/api/show", {"model": model}) as response:
        return "thinking" in json.load(response).get("capabilities", [])


def chat_ollama(model, effort, messages):
    payload = {
        "model": model,
        "messages": [{"role": "system", "content": SYSTEM_PROMPT}, *messages],
        "stream": True,
    }
    # Most local models only know thinking on or off.
    if can_think(model):
        payload["think"] = effort != "low"
    # Loading a large model takes a while.
    with ollama("/api/chat", payload, timeout=600) as response:
        for line in response:
            entry = json.loads(line)
            if entry.get("error"):
                raise RuntimeError(entry["error"])
            message = entry.get("message", {})
            if message.get("thinking"):
                emit("thinking")
            if message.get("content"):
                emit("text", message["content"])


# ---------- Commands ----------
def list_models():
    models = []
    if find_claude():
        models += [{"id": "claude:" + name, "label": label, "group": "Claude Code"}
                   for name, label in CLAUDE_MODELS]
    try:
        with ollama("/api/tags") as response:
            names = sorted(entry["name"] for entry in json.load(response)["models"])
        models += [{"id": "ollama:" + name, "label": name, "group": "Local (Ollama)"}
                   for name in names]
    except (OSError, ValueError, KeyError):
        pass        # Ollama is not running: only show the others
    print(json.dumps(models), flush=True)


def chat():
    request = json.loads(sys.stdin.readline())
    provider, _, model = request["model"].partition(":")
    effort = request.get("effort")
    if effort not in EFFORTS:
        effort = "medium"
    backend = {"claude": chat_claude, "ollama": chat_ollama}.get(provider)
    if not backend:
        raise RuntimeError("Unknown provider: " + provider)
    backend(model, effort, request["messages"])
    emit("done")


def main():
    # Stop button: leave normally, so Claude is stopped as well.
    signal.signal(signal.SIGTERM, lambda *_: sys.exit(0))
    command = sys.argv[1] if len(sys.argv) > 1 else ""
    if command == "models":
        list_models()
    elif command == "chat":
        try:
            chat()
        except urllib.error.HTTPError as error:
            emit("error", "Ollama: " + error_text(error))
        except urllib.error.URLError as error:
            emit("error", f"Ollama is not reachable: {error.reason}")
        except (RuntimeError, OSError, ValueError, KeyError) as error:
            emit("error", str(error))
    else:
        sys.exit(__doc__)


if __name__ == "__main__":
    main()

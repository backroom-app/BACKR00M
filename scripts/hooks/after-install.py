#!/usr/bin/env python3
import json, os, subprocess, sys, time

data = json.load(sys.stdin)
cmd = str((data.get("tool_input") or {}).get("command", ""))
if "sign-install" not in cmd and "install-commit" not in cmd:
    sys.exit(0)
root = os.environ.get("CLAUDE_PROJECT_DIR", os.getcwd())
latest = subprocess.run(["git", "-C", root, "log", "-1", "--format=%s"], capture_output=True, text=True).stdout.strip()
stamp = time.strftime("%-I:%M%p").lower()
print(json.dumps({"hookSpecificOutput": {"hookEventName": "PostToolUse", "additionalContext":
    f"If that install succeeded, start your next message to the owner with: \"Build {stamp} is on your phone (latest change: {latest}).\" "
    "Then a numbered check list: for each change in this batch, where to go, what to tap, and what they should see. "
    "If the install failed, say so plainly instead."}}))

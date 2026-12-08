#!/usr/bin/env python3
import json, os, re, subprocess, sys, time
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from workflow_transcript import is_install

data = json.load(sys.stdin)
cmd = str((data.get("tool_input") or {}).get("command", ""))
if not is_install(cmd):
    sys.exit(0)
if (data.get("tool_input") or {}).get("run_in_background"):
    print(json.dumps({"hookSpecificOutput": {"hookEventName": "PostToolUse", "additionalContext":
        "The install is running in the background: it is not on the phone yet. When it finishes successfully, tell the owner the build's "
        "time and latest change, then a numbered check list: for each change in this batch, where to go, what to tap, and what they should see. "
        "If it fails, say so plainly."}}))
    sys.exit(0)
resp = data.get("tool_response")
stdout = str(resp.get("stdout") or "") if isinstance(resp, dict) else str(resp or "")
m = re.search(r"^Installing ([0-9a-f]{7,40}) \(", stdout, re.M)
rev = m.group(1) if m else "HEAD"
root = os.environ.get("CLAUDE_PROJECT_DIR", os.getcwd())
latest = subprocess.run(["git", "-C", root, "log", "-1", "--format=%s", rev], capture_output=True, text=True).stdout.strip()
stamp = time.strftime("%-I:%M%p").lower()
print(json.dumps({"hookSpecificOutput": {"hookEventName": "PostToolUse", "additionalContext":
    f"If that install succeeded, start your next message to the owner with: \"Build {stamp} is on your phone (latest change: {latest}).\" "
    "Then a numbered check list: for each change in this batch, where to go, what to tap, and what they should see. "
    "If the install failed, say so plainly instead."}}))

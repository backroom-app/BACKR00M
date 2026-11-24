#!/usr/bin/env python3
import json, os, sys, tempfile
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from workflow_transcript import entries

CODE = (".swift", ".py", ".sh", ".yml", ".yaml", ".json", ".metal", ".plist")
MAX_REMINDERS = 2

data = json.load(sys.stdin)
root = os.environ.get("CLAUDE_PROJECT_DIR", os.getcwd())
stamp = os.path.join(root, ".gate-passed")
passed_at = os.path.getmtime(stamp) if os.path.exists(stamp) else 0
edited = set()
for e in entries(data["transcript_path"]):
    if e.get("type") != "assistant":
        continue
    for b in (e.get("message") or {}).get("content") or []:
        if isinstance(b, dict) and b.get("type") == "tool_use" and b.get("name") in ("Edit", "Write", "NotebookEdit"):
            p = (b.get("input") or {}).get("file_path", "")
            if p.startswith(root + "/") and p.endswith(CODE):
                edited.add(p)
newer = sorted(os.path.relpath(p, root) for p in edited if os.path.exists(p) and os.path.getmtime(p) > passed_at)
count_file = os.path.join(tempfile.gettempdir(), "amr-gate-reminders-%s" % data.get("session_id", "x"))
if not newer:
    if os.path.exists(count_file):
        os.remove(count_file)
    sys.exit(0)
count = int(open(count_file).read() or 0) if os.path.exists(count_file) else 0
if count >= MAX_REMINDERS:
    print(json.dumps({"systemMessage": "Stopped without a passing ./gate.sh after changing: " + ", ".join(newer[:5])}))
    sys.exit(0)
open(count_file, "w").write(str(count + 1))
print(json.dumps({"decision": "block", "reason": "You changed %s after the last passing ./gate.sh. Run ./gate.sh (in the background is fine), wait for it to pass, then report. If it can't pass for a reason outside your change, say so plainly instead of calling it done." % ", ".join(newer[:5])}))

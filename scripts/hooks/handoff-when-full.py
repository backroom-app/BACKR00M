#!/usr/bin/env python3
import glob, json, os, sys, time
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from workflow_transcript import entries, context_tokens, warn_once

LIMIT = int(os.environ.get("AMR_HANDOFF_TOKENS", "370000"))
data = json.load(sys.stdin)
if data.get("stop_hook_active"):
    sys.exit(0)
if context_tokens(entries(data["transcript_path"])) < LIMIT:
    sys.exit(0)
root = os.environ.get("CLAUDE_PROJECT_DIR", os.getcwd())
recent = [p for p in glob.glob(os.path.join(root, "docs", "**", "HANDOFF-*.md"), recursive=True) if time.time() - os.path.getmtime(p) < 1800]
if recent or not warn_once("handoff-%s" % data.get("session_id", "x")):
    sys.exit(0)
print(json.dumps({"decision": "block", "reason": "This chat is about 80% full. Unless the owner said to stay in this chat for big work, finish the batch, write docs/HANDOFF-<date>-<topic>.md (done, confirmed by owner, next), commit it, and tell them to open a new chat. This reminder shows once."}))

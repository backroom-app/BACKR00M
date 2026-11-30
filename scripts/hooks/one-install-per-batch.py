#!/usr/bin/env python3
import json, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from workflow_transcript import entries, installs_since_owner_spoke, owner_message_count, warn_once

data = json.load(sys.stdin)
cmd = str((data.get("tool_input") or {}).get("command", ""))
if "sign-install" not in cmd and "install-commit" not in cmd:
    sys.exit(0)
es = entries(data["transcript_path"])
if installs_since_owner_spoke(es) == 0:
    sys.exit(0)
if not warn_once("install-%s-%d" % (data.get("session_id", "x"), owner_message_count(es))):
    sys.exit(0)
print("This batch is already on the phone and the owner hasn't replied. Usually wait for them to test it. If they asked for more installs, run it again and it will go through.", file=sys.stderr)
sys.exit(2)

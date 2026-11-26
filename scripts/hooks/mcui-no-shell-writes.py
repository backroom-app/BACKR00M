#!/usr/bin/env python3
import json, re, sys
cmd = (json.load(sys.stdin).get("tool_input") or {}).get("command") or ""
if "Views/MCUI" in cmd and re.search(r"sed\s+-i|perl\s+-[a-z]*i|>\s*\S*Views/MCUI|\btee\b|open\([^)]*['\"]w|write_text|\bcp\b|\bmv\b", cmd):
    print(json.dumps({"hookSpecificOutput": {"hookEventName": "PreToolUse", "permissionDecision": "deny",
        "permissionDecisionReason": "Change files in Views/MCUI only with the Edit or Write tool, so the address-comment check sees every line."}}))

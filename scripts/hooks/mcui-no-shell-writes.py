#!/usr/bin/env python3
import json, re, sys
data = json.load(sys.stdin)
cmd = (data.get("tool_input") or {}).get("command") or ""
inside = re.search(r"/Views/MCUI\b", data.get("cwd") or "") or re.search(r"\b(?:cd|pushd)\s+['\"]?\S*\bMCUI\b", cmd)
names = inside or re.search(r"\bMCUI\b", cmd)
start = r"(?:^|[;&|(){}`\n]|-exec(?:dir)?\s)\s*(?:(?:sudo|then|do|else|exec|command|nohup|time|xargs)(?:\s+-\S+(?:\s+[^\s-]\S*)?)*\s+)*(?:git\s+)?(?:/\S*/)?"
writes = re.search(
    r"\b(?:sed|perl)\b[^|;&\n]*\s-[a-zA-Z]*i|\bsed\b[^|;&\n]*--in-place|>>?\s*\S*\bMCUI\b"
    + "|" + start + r"(?:tee|cp|mv|rsync|ditto|install)(?![\w.-])"
    + r"|\bopen\([^)]*,\s*(?:mode\s*=\s*)?['\"](?:r\+|[wax])|\.open\(\s*(?:mode\s*=\s*)?['\"](?:r\+|[wax])"
    + r"|write_(?:text|bytes)|shutil\.(?:copy\w*|move)|os\.(?:rename|replace)", cmd
) or (inside and re.search(r"(?<![0-9&>])>>?\s*[^\s&/]", cmd))
if names and writes:
    print(json.dumps({"hookSpecificOutput": {"hookEventName": "PreToolUse", "permissionDecision": "deny",
        "permissionDecisionReason": "Change files in Views/MCUI only with the Edit or Write tool, so the address-comment check sees every line."}}))

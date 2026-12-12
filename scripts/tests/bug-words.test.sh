#!/bin/zsh
here=${0:A:h}
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
fail=0
list=$here/bug-words/speed-reports.txt
hook=$here/../hooks/tdd-open-bugs.py
git -C $tmpdir init -q
git -C $tmpdir -c user.name=t -c user.email=t@t -c commit.gpgsign=false commit -q --allow-empty -m start
python3 - $list $tmpdir/tr.jsonl <<'EOF'
import json, sys
lines = [l.rstrip("\n") for l in open(sys.argv[1]) if l.strip() and not l.startswith("#")]
with open(sys.argv[2], "w") as out:
    for i, l in enumerate(lines):
        out.write(json.dumps({"type": "user", "timestamp": "2026-01-01T%02d:%02d:00Z" % (i // 60, i % 60), "message": {"content": l}}) + "\n")
EOF
print -r -- "{\"session_id\":\"bw$$\",\"transcript_path\":\"$tmpdir/tr.jsonl\"}" | CLAUDE_PROJECT_DIR=$tmpdir python3 $hook >/dev/null 2>&1
missed=$(python3 - $list $tmpdir/.tdd/open-bugs.json <<'EOF'
import json, sys
lines = [" ".join(l.split()) for l in open(sys.argv[1]) if l.strip() and not l.startswith("#")]
try:
    logged = {b["text"] for b in json.load(open(sys.argv[2]))}
except (OSError, ValueError):
    logged = set()
for l in lines:
    if l not in logged:
        print(l)
EOF
)
[[ -z $missed ]] || { print -r -- "FAIL the bug hook does not log these speed reports (review c, L1: every sentence the hook counted on Dec 12 counts, and when unsure it counts):"; print -r -- "$missed" | sed 's/^/  /'; fail=1 }
[[ $fail -eq 0 ]] && echo "bug-words: ok"
exit $fail

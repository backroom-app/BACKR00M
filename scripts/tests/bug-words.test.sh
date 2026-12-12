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
planted=$(python3 - $here/../hooks $list <<'EOF'
import sys
sys.path.insert(0, sys.argv[1])
import bug_words as w
dec12 = r"\b(doesn't|does not|don't work|isn't|is not|aren't|not working|broken|still|wrong|missing|too (small|big|far|close|slow|fast)|can't|cannot|won't|no longer|crash\w*|bug|lag\w*|slow\w*|stutter\w*|hitch\w*|freez\w*|froze\w*|smooth\w*|jank\w*|choppy)\b"
if w.pattern(w.OLD).pattern != dec12:
    print("OLD is not the Dec 12 hook's word list word for word, so a report it counted may not count now")
if w.SHAPES[:len(w.OLD)] != w.OLD:
    print("the hook does not count every word of OLD")
old_speed = [r"lag\w*", r"slow\w*", r"stutter\w*", r"hitch\w*", r"freez\w*", r"froze\w*", r"smooth\w*", r"jank\w*", "choppy"]
for shape in old_speed:
    if shape not in w.SPEED:
        print("SPEED leaves out %r, a speed word the Dec 12 hook counted (review M8)" % shape)
lines = [l.rstrip("\n") for l in open(sys.argv[2]) if l.strip() and not l.startswith("#")]
for shape in w.SPEED:
    rest = [s for s in w.SHAPES if s != shape]
    if all(w.reports(l, rest) for l in lines):
        print("no listed report needs %r: add the sentence it alone catches, or the shape is not tested" % shape)
EOF
)
[[ -z $planted ]] || { print -r -- "FAIL $planted"; fail=1 }
[[ $fail -eq 0 ]] && echo "bug-words: ok"
exit $fail

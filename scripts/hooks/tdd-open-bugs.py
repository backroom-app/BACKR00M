#!/usr/bin/env python3
import datetime, hashlib, json, os, re, subprocess, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from workflow_transcript import entries, is_owner_message, warn_once

BUG = re.compile(r"\b(doesn't|does not|don't work|isn't|is not|aren't|not working|broken|still|wrong|missing|too (small|big|far|close|slow|fast)|can't|cannot|won't|no longer|crash\w*|bug|pixelat\w*|blurry"
                 r"|lags|lagg(y|ing|ed)|choppy|janky|sluggish|stutter(s|ing|ed|y)|hitch(es|ing|ed)|froze|freezes|freezing"
                 r"|(is|are|was|were|feels?|felt|so|too|really|very|super|kinda|pretty) (slow\w*|laggy|choppy|janky)"
                 r"|(is|was|got|gets|stays|stayed|went) frozen"
                 r"|(some|a lot of|lots of|so much|a bit of|bad|any) (lag|stutter|jank)"
                 r"|(not|never|should be|needs to be|has to be|must be) (smooth|snappy|instant))\b")
PORTS = ("Backroom/Views/MCUI/", "Backroom/Views/MusicNP/")
data = json.load(sys.stdin)
if data.get("stop_hook_active"):
    sys.exit(0)
root = os.environ.get("CLAUDE_PROJECT_DIR", os.getcwd())
store = os.path.join(root, ".tdd", "open-bugs.json")


def git(*args):
    r = subprocess.run(["git", "-C", root] + list(args), capture_output=True, text=True)
    return r.stdout if r.returncode == 0 else ""


def words(s):
    return re.sub(r"[^a-z0-9']+", " ", s.lower().replace("’", "'")).split()


def text_of(e):
    c = e["message"]["content"]
    if isinstance(c, list):
        c = " ".join(b.get("text", "") for b in c if isinstance(b, dict) and b.get("type") == "text")
    return " ".join(c.split())[:300]


def epoch(ts):
    try:
        return int(datetime.datetime.fromisoformat(ts.replace("Z", "+00:00")).timestamp())
    except (ValueError, AttributeError):
        return 0


def quotes(bug, message):
    b, m = words(bug), " %s " % " ".join(words(message))
    n = min(4, len(b))
    return n > 0 and any(" %s " % " ".join(b[i:i + n]) in m for i in range(len(b) - n + 1))


def red_proved(c):
    for p in git("diff-tree", "--root", "--no-commit-id", "--name-only", "-r", "--diff-filter=AM", c, "--", "scripts/tests/*.test.sh", "Tests/BackroomCoreTests/*.swift").split():
        blob = subprocess.run(["git", "-C", root, "show", "%s:%s" % (c, p)], capture_output=True).stdout
        if os.path.exists(os.path.join(root, ".tdd", "red", hashlib.sha256(blob).hexdigest() + ".txt")):
            return True
    return False


try:
    bugs = json.load(open(store))
except (OSError, ValueError):
    bugs = []
known = {(b["time"], b["text"]) for b in bugs}
session = data.get("session_id", "x")
for e in entries(data["transcript_path"]):
    if not is_owner_message(e):
        continue
    text = text_of(e)
    t = epoch(e.get("timestamp"))
    if BUG.search(text.lower().replace("’", "'")) and (t, text) not in known:
        bugs.append({"text": text, "time": t, "closed": None, "session": session})
        known.add((t, text))

commits, messages = [], {}
for record in git("log", "-200", "--format=%H %ct%n%B%x00").split("\0"):
    head, _, msg = record.strip("\n").partition("\n")
    if not head:
        continue
    h, ct = head.split()
    commits.append((h, int(ct)))
    messages[h] = msg
oldest = list(reversed(commits))
place = {h[:9]: i for i, (h, _) in enumerate(oldest)}
for b in bugs:
    last = (b.get("closed") or b.get("reopened") or {}).get("commit")
    for h, ct in oldest[place.get(last, -1) + 1:]:
        if ct < b["time"]:
            continue
        msg = messages[h]
        said = {k: v for k, v in re.findall(r"^(Not-a-bug|No-test|Closes-bug|Reopens-bug):(.*)$", msg, re.M) if quotes(b["text"], v)}
        if "Reopens-bug" in said:
            b["closed"], b["reopened"] = None, {"commit": h[:9]}
        elif "Not-a-bug" in said:
            b["closed"] = {"commit": h[:9], "how": "not a bug"}
        elif "No-test" in said:
            b["closed"] = {"commit": h[:9], "how": "no-test"}
        elif "Closes-bug" in said and red_proved(h):
            b["closed"] = {"commit": h[:9], "how": "red test"}

if bugs:
    os.makedirs(os.path.dirname(store), exist_ok=True)
    json.dump(bugs, open(store, "w"), indent=1)

app_time = 0
for h, ct in commits:
    files = git("diff-tree", "--root", "--no-commit-id", "--name-only", "-r", h, "--", "Backroom/").split()
    if any(not f.startswith(PORTS) for f in files):
        app_time = ct
        break
late = [b for b in bugs if not b.get("closed") and b.get("session") == session and b["time"] < app_time]
if not late:
    sys.exit(0)
key = hashlib.sha1("|".join(b["text"] for b in late).encode()).hexdigest()[:12]
if not warn_once("tdd-%s-%s" % (session, key)):
    sys.exit(0)
listed = "; ".join('"%s"' % b["text"][:80] for b in late)
print(json.dumps({"decision": "block", "reason": "App code changed after these owner bug reports, with no test proven red for them: %s. If it can be tested in code: write the test, run scripts/tdd-red.sh <test> before the fix, then commit with a 'Closes-bug: <a few words of the report>' line. If it can't (looks, animation), add 'No-test: <a few words of the report>, <why>' to the fix commit. If the message was not a bug report, close it with 'Not-a-bug: <a few words of the report>, <why>' on any commit. This reminder shows once." % listed}))

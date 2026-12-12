#!/bin/zsh
cd "${0:A:h}/../.." || exit 1
command -v swiftc >/dev/null 2>&1 || exec sh scripts/skip-step.sh "screens-take: no swiftc, skipped"
tmpdir=$(mktemp -d) || exit 1
trap 'rm -rf "$tmpdir"' EXIT
fakes=$PWD/scripts/tests/screens-take
core=(Backroom/Core/Support/NamedScreen.swift Backroom/Core/Library/HomePage.swift Backroom/Core/Shared/FavoriteSymbol.swift)
swiftc -o $tmpdir/lines $core scripts/screens/main.swift 2>$tmpdir/build.log || { print -r -- "FAIL: scripts/screens/main.swift does not build with the three Core files"; cat $tmpdir/build.log; exit 1 }
fail=0
names=$(python3 -I scripts/screens/take.py names 2>&1)
expected=$(awk '/^enum NamedScreen/ { on = 1; next } on && /^$/ { exit } on && /^    case / { if (match($0, /"[^"]+"/)) print substr($0, RSTART + 1, RLENGTH - 2); else { sub(/^    case /, ""); print } }' Backroom/Core/Support/NamedScreen.swift)
[[ -n $expected && $names == $expected ]] || { print -r -- "FAIL: take.py names printed '$names', not NamedScreen.allCases '$expected'"; fail=1 }
[[ $($tmpdir/lines names) == $expected ]] || { print -r -- "FAIL: main.swift names is not NamedScreen.allCases"; fail=1 }
mkdir -p $tmpdir/Fake.app
python3 -I -c 'import plistlib, sys; plistlib.dump({"CFBundleIdentifier": "app.fake.screens"}, open(sys.argv[1], "wb"))' $tmpdir/Fake.app/Info.plist
python3 -I - $tmpdir $tmpdir/lines ${(f)names} <<'PY' || exit 1
import json, os, subprocess, sys
tmp, lines, names = sys.argv[1], sys.argv[2], sys.argv[3:]
def line(*args):
    return subprocess.run([lines] + list(args), check=True, capture_output=True, text=True).stdout.rstrip("\n")
ready = {n: line("ready", n, "2", "1") for n in names}
def base():
    return {n: {"1": {"writes": [ready[n] + "\n"], "shots": [{}, {}]}, "2": {"writes": [ready[n] + "\n"], "shots": [{}, {}]}} for n in names}
a = base()
r = ready["terms"]
a["terms"]["1"] = {"writes": ["hello from the app\n", r[:9], r[9:] + "\r\nafter ready\r\n"], "shots": [{}, {}]}
same_pixels = {"px": [[0, 1, [1, 2, 3]]], "meta": "two", "filters": "mixed"}
a["terms"]["2"] = {"writes": [r + "\r\n"], "shots": [same_pixels, same_pixels]}
row2 = [1, 2, [9, 9, 9]]
a["library-empty"]["1"] = {"writes": [ready["library-empty"] + "\n"], "shots": [{}, {"px": [row2]}, {"px": [row2], "meta": "m"}]}
a["library-empty"]["2"] = {"writes": [ready["library-empty"] + "\n"], "shots": [{"px": [row2, [3, 2, [0, 0, 0]]]}] * 2}
b = base()
b["terms"]["1"] = {"writes": [line("fail", "terms", "never shown", "x" * 70000) + "\n"], "ignores_terminate": True}
b["library-empty"]["1"] = {"writes": []}
b["terms"]["2"] = {"writes": [ready["terms"] + "\n"], "shots": ["hang"]}
b["library-empty"]["2"] = {"writes": [], "ends": True}
c = {n: {"1": {"writes": [], "ends": True}} for n in names}
d = base()
d["terms"]["1"] = {"writes": [ready["terms"] + "\n"], "shots": [{"px": [[2, 3, [i, i, i]]]} for i in range(6)]}
for case, screens, extra in (("a", a, {}), ("b", b, {"keychain_fails": True}), ("c", c, {}), ("d", d, {})):
    os.makedirs(os.path.join(tmp, case, "state"))
    json.dump(dict(screens=screens, **extra), open(os.path.join(tmp, case, "state", "scenario.json"), "w"))
PY
take() {
  local dir=$tmpdir/$1
  FAKE_STATE=$dir/state FAKE_OUT=$dir/out FAKE_UDID=UDID-1 HOME=$dir PATH=$fakes:$PATH \
    python3 -I scripts/screens/take.py run --deadline $2 UDID-1 $tmpdir/Fake.app $dir/out > $dir/stdout 2>&1
  print -r -- $? > $dir/code
}
take a 20
take b 3
take c 5
take d 10
python3 -I - $tmpdir ${(f)names} <<'PY' || fail=1
import os, sys
tmp, names = sys.argv[1], sys.argv[2:]
bad = []
def read(*p):
    path = os.path.join(tmp, *p)
    return open(path, errors="replace").read() if os.path.exists(path) else ""
def check(ok, what):
    if not ok:
        bad.append(what)
def screens_of(case):
    calls = read(case, "state", "calls.log").splitlines()
    groups, current = [], None
    for c in calls:
        if c.startswith("uninstall"):
            current = [c]
            groups.append(current)
        elif current is not None:
            current.append(c)
    return calls, groups
def shape(group, name, shots):
    want = ["keychain reset", "install", "launch %s --console-pty --terminate-running-process UDID-1" % name]
    if shots:
        want.append("lsof")
        want += ["screenshot %s %d" % (name, i) for i in range(1, shots + 1)]
    want.append("terminate")
    return group[1:] == want
head = 8
calls, groups = screens_of("a")
check(read("a", "code").strip() == "1", "a: a pass 2 difference must fail the run")
check(calls[:2] == ["bootstatus", "status_bar override --time 9:41 --batteryState charged --batteryLevel 100 --cellularBars 4 --wifiBars 3"], "a: boot and the status bar override come first: %s" % calls[:2])
check(len(groups) == 2 * len(names), "a: every screen runs in both passes: %d groups" % len(groups))
order = names + names
for k, g in enumerate(groups):
    check(g[0] == "uninstall index=%d" % (head + k), "a: screen %d starts with %s, so the line of the screen before it is not in index.txt yet" % (k, g[0]))
    if k < len(order):
        n = order[k]
        shots = 3 if (n, k // len(names)) == ("library-empty", 0) else 2
        check(shape(g, n, shots), "a: %s pass %d ran %s" % (n, k // len(names) + 1, g[1:]))
index = read("a", "out", "index.txt")
lines = index.splitlines()
check(bool(lines) and lines[0].startswith("commit\t") and "device\tiPhone Fake" in index and "runtime\tcom.apple.CoreSimulator.SimRuntime.iOS-26-3" in index, "a: index head names the commit, device and runtime")
check("locale\ten_US" in index and "timezone\tUTC" in index, "a: index head names the locale and time zone")
def row(case, name, number):
    for l in read(case, "out", "index.txt").splitlines():
        if l.startswith(name + "\tpass=%d\t" % number):
            return l
    return ""
check("result=ready" in row("a", "terms", 1) and "shot=2" in row("a", "terms", 1) and "slow=0" in row("a", "terms", 1), "a: terms pass 1 (READY split across writes, \\r\\n, two lines in one write): " + row("a", "terms", 1))
check("network=Backroom 4242 runner 7u IPv4 0x1 0t0 TCP 127.0.0.1:5000 (LISTEN)" in row("a", "terms", 1), "a: the network probe is recorded: " + row("a", "terms", 1))
check("shot=3" in row("a", "library-empty", 1) and "slow=3" in row("a", "library-empty", 1), "a: a moved pixel below the mask is caught, and each shot is decoded at most once: " + row("a", "library-empty", 1))
check("slow=0" in row("a", "terms", 2), "a: byte-equal shots skip decoding: " + row("a", "terms", 2))
check("equal\tterms\tyes\tdecodes=2" in index, "a: a change in the masked rows, PNG metadata and filters is equal")
check("equal\tlibrary-empty\tno\tdecodes=1" in index, "a: one changed pixel below the mask differs, and the pass 1 shot is not decoded again")
check(os.path.exists(os.path.join(tmp, "a", "out", "pass1", "terms.png")) and os.path.exists(os.path.join(tmp, "a", "out", "pass1", "library-empty.png")), "a: pass 1 keeps every picture")
check(os.path.exists(os.path.join(tmp, "a", "out", "pass2", "library-empty.png")) and not os.path.exists(os.path.join(tmp, "a", "out", "pass2", "terms.png")), "a: pass 2 keeps only the pictures that differ")
check("FAILED library-empty: pass 2 differs from pass 1" in read("a", "stdout"), "a: the run names the screen that differs")
check(not any(l.startswith("FAILED terms") for l in read("a", "stdout").splitlines()), "a: terms did not fail")
console = read("a", "out", "console-terms-1.log")
check("hello from the app" in console and "after ready" in console, "a: the console log keeps the app's lines")
calls, groups = screens_of("b")
out = read("b", "stdout")
check(read("b", "code").strip() == "1", "b: failures fail the run")
check(len(groups) == 2 * len(names), "b: every screen is still tried after each failure: %d groups" % len(groups))
check("FAILED terms (pass 1): SCREEN-FAIL never shown " + "x" * 70000 in out, "b: a SCREEN-FAIL line longer than one read is parsed whole")
check("FAILED library-empty (pass 1): deadline passed before SCREEN-READY" in out, "b: a silent app fails at its deadline")
check("FAILED terms (pass 2): timeout: xcrun simctl io" in out, "b: a screenshot that never returns fails the screen")
check("FAILED library-empty (pass 2): console ended (crash?)" in out, "b: an app whose output ends fails")
check(all(len(g) > 2 and g[1] == "keychain reset" and g[2] == "install" for g in groups), "b: a failed keychain reset is logged and the install goes on")
check("keychain reset failed: keychain reset is not supported" in read("b", "out", "console-terms-1.log"), "b: the keychain failure is in the console log")
check(len(groups) > 1 and groups[0][-1] == "terminate" and groups[1][0].startswith("uninstall"), "b: after a launch that ignores terminate, the next screen starts")
check(len(groups) > len(names) and groups[len(names)][-1] == "terminate", "b: a screen whose screenshot hangs is still terminated")
calls, groups = screens_of("c")
check(read("c", "code").strip() == "1" and "FAILED console channel carried nothing" in read("c", "stdout"), "c: a pass 1 without any SCREEN- line fails the run")
check(len(groups) == len(names), "c: pass 2 is skipped: %d groups" % len(groups))
check("pass2\tskipped: console channel carried nothing" in read("c", "out", "index.txt"), "c: index.txt says pass 2 was skipped")
calls, groups = screens_of("d")
check("result=still moving" in row("d", "terms", 1) and "slow=6" in row("d", "terms", 1), "d: six different shots fail as still moving: " + row("d", "terms", 1))
check(len(groups) > 0 and len([c for c in groups[0] if c.startswith("screenshot")]) == 6, "d: at most six shots")
check("FAILED terms (pass 1): still moving" in read("d", "stdout") and "equal\tterms\tno (not pictured in both passes)" in read("d", "out", "index.txt"), "d: the moving screen is named and not compared")
check("FAILED library-empty" not in read("d", "stdout"), "d: the next screen is pictured after a moving one")
for b in bad:
    print("FAIL: " + b)
sys.exit(1 if bad else 0)
PY
(( fail )) || print -r -- "screens-take: ok"
exit $fail

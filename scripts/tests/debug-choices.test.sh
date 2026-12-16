#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d)
trap 'rm -rf $tmpdir' EXIT
fail=0
[[ -f scripts/debug-choices.py ]] || { print -r -- "FAIL: there is no guard that Debug pickers are listed in docs/DEBUG-CHOICES.md (scripts/debug-choices.py)"; exit 1 }
grep -qx 'python3 scripts/debug-choices.py' scripts/gate/portable.txt || { print -r -- "FAIL: python3 scripts/debug-choices.py is not a gate step"; fail=1 }
out=$(python3 scripts/debug-choices.py 2>&1) || { print -r -- "FAIL: the real tree fails the guard: $out"; fail=1 }
for want in EdgeGlassPick.swift NoteRingSections.swift NowPlayingHost.swift; do
  grep -qF -- $want docs/DEBUG-CHOICES.md || { print -r -- "FAIL: docs/DEBUG-CHOICES.md does not list $want"; fail=1 }
done
mkdir -p $tmpdir/Backroom/Debug $tmpdir/Backroom/Views $tmpdir/docs
cp docs/DEBUG-CHOICES.md $tmpdir/docs/
python3 scripts/debug-choices.py $tmpdir >/dev/null 2>&1 || { print -r -- "FAIL: an empty tree failed the guard"; fail=1 }
printf '%s\n' '#if DEBUG' 'struct ZZPick: View { var body: some View { Picker("Ring", selection: $x) { } } }' '#endif' > $tmpdir/Backroom/Debug/ZZPick.swift
out=$(python3 scripts/debug-choices.py $tmpdir 2>&1) && { print -r -- "FAIL: a new Debug Picker not listed in docs/DEBUG-CHOICES.md passed"; fail=1 }
[[ $out == *ZZPick.swift* ]] || { print -r -- "FAIL: the guard did not name the unlisted file: $out"; fail=1 }
print -r -- "- ZZPick.swift: planted" >> $tmpdir/docs/DEBUG-CHOICES.md
python3 scripts/debug-choices.py $tmpdir >/dev/null 2>&1 || { print -r -- "FAIL: a listed Debug Picker failed the guard"; fail=1 }
printf '%s\n' 'let s = LaunchSwitch(environmentKey: "AMR_ZZ", defaultsKey: "ZZ")' > $tmpdir/Backroom/Views/ZZHost.swift
python3 scripts/debug-choices.py $tmpdir >/dev/null 2>&1 && { print -r -- "FAIL: a new launch switch not listed in docs/DEBUG-CHOICES.md passed"; fail=1 }
printf '%s\n' '#if DEBUG' 'Toggle("Wide Rim", isOn: $wide)' '#endif' > $tmpdir/Backroom/Views/ZZView.swift
print -r -- "- ZZHost.swift: planted" >> $tmpdir/docs/DEBUG-CHOICES.md
python3 scripts/debug-choices.py $tmpdir >/dev/null 2>&1 && { print -r -- "FAIL: a Toggle inside #if DEBUG outside Backroom/Debug, not listed, passed"; fail=1 }
(( fail )) || print -r -- "ok: every Debug picker is listed in docs/DEBUG-CHOICES.md"
exit $fail

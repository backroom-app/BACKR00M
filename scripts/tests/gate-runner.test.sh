#!/bin/zsh
here=${0:A:h}/../..
t=$(mktemp -d); trap 'rm -rf $t' EXIT
fail=0
mkdir -p $t/scripts/gate
cp $here/gate.sh $t/
nap=20.$$
print -r -- "sleep $nap" > $t/slow.sh
print -r -- 'echo boom; exit 3' > $t/bad.sh
run() { (cd $t && AMR_STEP_SECONDS=${limit:-900} sh gate.sh "$@" 2>&1) }

print -r -- 'sh slow.sh
sh bad.sh
true' > $t/scripts/gate/portable.txt
print -r -- 'false' > $t/scripts/gate/mac.txt
limit=2
started=$SECONDS
out=$(run scripts/gate/portable.txt); code=$?
limit=
[[ $code -ne 0 ]] || { print "FAIL: a run with a failing step passed"; fail=1 }
(( SECONDS - started < 15 )) || { print "FAIL: a hung step was not stopped at its time limit"; fail=1 }
[[ $out == *"FAILED (exit 142"*"sh slow.sh"* && $out == *"stopped after 2 s"* ]] || { print -r -- "FAIL: the stopped step is not named with its limit: $out"; fail=1 }
[[ $out == *"FAILED (exit 3"*"sh bad.sh"*boom* ]] || { print -r -- "FAIL: a failing step's log is not shown: $out"; fail=1 }
[[ $out == *"gate: 3 steps ran, 2 failed"* ]] || { print -r -- "FAIL: wrong count: $out"; fail=1 }
pgrep -f "sleep $nap" >/dev/null && { print "FAIL: a stopped step's child process is still running"; pkill -f "sleep $nap"; fail=1 }

print -r -- 'sh -c "[ -z \"$AMR_GATE_DIR$AMR_GATE_COPY\" ]"' > $t/scripts/gate/portable.txt
print -r -- 'echo mac' > $t/scripts/gate/mac.txt
out=$(run); code=$?
if [[ $(uname) != Darwin ]]; then
  [[ $code -eq 0 ]] || { print -r -- "FAIL: a passing run failed: $out"; fail=1 }
  [[ $out == *"1 steps of the other step list were not run on this machine"* ]] || { print -r -- "FAIL: a run that skips the other list does not say so: $out"; fail=1 }
  [[ -e $t/.gate-passed ]] && { print "FAIL: a run that skipped steps wrote .gate-passed"; fail=1 }
fi

print -r -- 'true' > $t/scripts/gate/portable.txt
print -r -- 'zsh true' > $t/scripts/gate/mac.txt
out=$(run); code=$?
[[ $code -ne 0 && $out == *"listed more than once"* ]] || { print -r -- "FAIL: a step listed twice under another spelling was not refused: $out"; fail=1 }

: > $t/scripts/gate/portable.txt
print -r -- 'echo mac' > $t/scripts/gate/mac.txt
out=$(run scripts/gate/portable.txt); code=$?
[[ $code -ne 0 && $out == *"no steps"* ]] || { print -r -- "FAIL: an empty step list passed: $out"; fail=1 }
[[ -e $t/sh.log || -e $t/sh.code ]] && { print "FAIL: an empty step list left files in the tree"; fail=1 }

print -r -- 'echo "ok: kept line"' > $t/kept.sh
print -r -- 'sh kept.sh' > $t/scripts/gate/portable.txt
print -r -- 'echo mac' > $t/scripts/gate/mac.txt
out=$(cd $t && AMR_GATE_LOGS=$t/logs sh gate.sh scripts/gate/portable.txt 2>&1); code=$?
kept=$(cat $t/logs/*.log(N) 2>/dev/null)
[[ $code -eq 0 && $out != *"kept line"* ]] || { print -r -- "FAIL: a passing step's output shows in the run: $out"; fail=1 }
[[ $kept == *"step: sh kept.sh"* && $kept == *"ok: kept line"* && $kept == *"exit 0 after "*" s"* ]] || { print -r -- "FAIL: with AMR_GATE_LOGS a passing step's output, exit code and seconds are not kept: $kept"; fail=1 }

[[ $fail -eq 0 ]] && print "gate-runner: ok"
exit $fail

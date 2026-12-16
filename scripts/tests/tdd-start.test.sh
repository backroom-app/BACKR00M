#!/bin/zsh
here=${0:A:h}/..
t=$(mktemp -d); trap 'rm -rf $t' EXIT
fail=0
export AMR_TDD_ASK=false
unset GITHUB_ACTIONS AMR_TDD_GREEN
g() { git -C $t -c user.name=t -c user.email=t@t -c commit.gpgsign=false "$@" >/dev/null 2>&1 }
check() { AMR_TDD_ROOT=$t AMR_GATE_LISTS=scripts/gate/portable.txt AMR_TDD_BASE=${base:-} zsh $here/tdd-check.sh 2>&1 }
expect() {
  if [[ $1 == pass && $3 -ne 0 ]] || [[ $1 == fail && $3 -eq 0 ]]; then
    print -r -- "FAIL: $2: expected $1, got exit $3: ${4[1,300]}"; fail=1
  fi
}
g init -q -b main
mkdir -p $t/scripts/gate $t/Backroom $t/docs && : > $t/scripts/gate/portable.txt
print a > $t/docs/a.md && g add -A && g commit -qm start
a=$(git -C $t rev-parse HEAD)
print bug > $t/Backroom/x.swift && g add -A && g commit -qm "app code with no test and no No-test"
b=$(git -C $t rev-parse HEAD)
print c > $t/docs/c.md && g add -A && g commit -qm docs
out=$(check); expect fail "a fresh clone with no start point checks nothing and fails" $? "$out"
rm -f $t/.tdd/checked
mkdir -p $t/.tdd && print -r -- "$b # start" > $t/.tdd/start
out=$(check); expect pass "a committed .tdd/start after the bad commit checks only the commits after it" $? "$out"
[[ $out == *"tdd: checked"*".tdd/start"* ]] || { print -r -- "FAIL: the range line does not name .tdd/start: ${out[1,300]}"; fail=1 }
rm -f $t/.tdd/checked
print -r -- "$a" > $t/.tdd/start
out=$(check); expect fail "a .tdd/start before the bad commit still checks it" $? "$out"
rm -f $t/.tdd/checked
print -r -- "0123456789012345678901234567890123456789" > $t/.tdd/start
out=$(check); expect fail "a .tdd/start that is no commit here is not a start point" $? "$out"
print -r -- "$a" > $t/.tdd/start && g add -A && g commit -qm "start file"
g update-ref refs/remotes/origin/main HEAD
g checkout -qb feature
print d > $t/docs/d.md && g add -A && g commit -qm "feature docs"
rm -f $t/.tdd/checked
base=origin/main
out=$(check); expect pass "a branch checks only its own commits, after its merge base with the base branch" $? "$out"
g checkout -q main
rm -f $t/.tdd/checked
out=$(check); expect fail "the base branch itself is checked from .tdd/start" $? "$out"
g checkout -q feature
rm -f $t/.tdd/checked
base=
out=$(check); expect fail "with no base branch a branch is checked from .tdd/start" $? "$out"
(( fail )) || print -r -- "ok: the test-first check starts at .tdd/start or the branch's merge base"
exit $fail

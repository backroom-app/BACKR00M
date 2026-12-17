#!/bin/zsh
here=${0:A:h}/..
t=$(mktemp -d); trap 'rm -rf $t' EXIT
fail=0
export AMR_TDD_ASK=false
g() { git -C $t -c user.name=t -c user.email=t@t -c commit.gpgsign=false "$@" >/dev/null 2>&1 }
lists=scripts/gate/portable.txt
green=
green=
actions=
check() { AMR_TDD_ROOT=$t AMR_GATE_LISTS=$lists AMR_TDD_GREEN=$green GITHUB_ACTIONS=$actions zsh $here/tdd-check.sh 2>&1 }
red() { AMR_TDD_ROOT=$t zsh $here/tdd-red.sh "$1" 2>&1 }
expect() {
  local want=$1 name=$2 code=$3 out=$4 must=$5
  if [[ $want == pass && $code -ne 0 ]] || [[ $want == fail && $code -eq 0 ]]; then
    print -r -- "FAIL: $name: expected $want, got exit $code: $out"; fail=1
  elif [[ -n $must && $out != *$must* ]]; then
    print -r -- "FAIL: $name: output lacks '$must': $out"; fail=1
  fi
}
newtest() {
  mkdir -p $t/scripts/tests $t/scripts/gate $t/src
  print -r -- "scripts/tests/$1.test.sh" >> $t/scripts/gate/${3:-portable}.txt
  print -r -- "#!/bin/zsh
grep -q $2 \${0:A:h}/../../src/code.txt || { echo 'code.txt lacks $2'; exit 1 }" > $t/scripts/tests/$1.test.sh
  chmod +x $t/scripts/tests/$1.test.sh
}

g init -q
mkdir -p $t/src && print old > $t/src/code.txt
g add -A && g commit -qm start
out=$(check); expect fail "a clone with no earlier pass and no answer from GitHub checks nothing and says so" $? "$out" "nothing checked"
[[ ! -f $t/.tdd/checked ]] || { print "FAIL: the marker moved although nothing was checked"; fail=1 }
[[ $(cat $t/.tdd/range) == "nothing checked"* ]] || { print "FAIL: the range note does not say nothing was checked"; fail=1 }
mkdir -p $t/.tdd && git -C $t rev-parse HEAD > $t/.tdd/checked

newtest a fixed-a
out=$(red scripts/tests/a.test.sh); expect pass "red record for a failing test" $? "$out"
[[ -n $(print -r -- $t/.tdd/red/*.txt(N)) ]] || { print "FAIL: no red record written"; fail=1 }
cat $t/.tdd/red/*.txt(N) </dev/null | grep -q 'code.txt lacks fixed-a' || { print "FAIL: red record misses the failure output"; fail=1 }
cat $t/.tdd/red/*.txt(N) </dev/null | grep -q 'scripts/tests/a.test.sh' || { print "FAIL: red record misses the test path"; fail=1 }
print fixed-a > $t/src/code.txt
out=$(red scripts/tests/a.test.sh); expect fail "red refuses a proof while code other than the test differs from HEAD" $? "$out" "differ from HEAD"
g add -A && g commit -qm "fix a"
out=$(red scripts/tests/a.test.sh); expect fail "red refuses a passing test" $? "$out" "not red"
out=$(check); expect pass "test with matching red proof" $? "$out"
[[ $(cat $t/.tdd/checked 2>/dev/null) == $(git -C $t rev-parse HEAD) ]] || { print "FAIL: marker did not advance"; fail=1 }

newtest b fixed-b
print fixed-a fixed-b > $t/src/code.txt
g add -A && g commit -qm "b without proof"
nb=$(git -C $t rev-parse --short HEAD)
out=$(check); expect fail "test without red proof" $? "$out" "scripts/tests/b.test.sh"
[[ $out == *$nb* ]] || { print -r -- "FAIL: message does not name commit $nb: $out"; fail=1 }
[[ $(cat $t/.tdd/checked 2>/dev/null) != $(git -C $t rev-parse HEAD) ]] || { print "FAIL: marker advanced past a failure"; fail=1 }
g commit -q --amend -m "b without proof" -m "Test-edit: b.test.sh reworded only"
nb=$(git -C $t rev-parse --short HEAD)
out=$(check); expect pass "Test-edit trailer accepted" $? "$out" "tdd: $nb Test-edit: b.test.sh reworded only"
chmod -x $t/scripts/tests/b.test.sh; g add -A && g commit -qm "b mode only"
out=$(check); expect pass "mode-only change needs no red proof" $? "$out"

newtest c fixed-c
out=$(red scripts/tests/c.test.sh); expect pass "red record for c" $? "$out"
print -r -- "echo extra" >> $t/scripts/tests/c.test.sh
print fixed-a fixed-b fixed-c > $t/src/code.txt
g add -A && g commit -qm "c edited after proof"
out=$(check); expect fail "test edited after its red proof" $? "$out" "scripts/tests/c.test.sh"

g reset -q --hard HEAD~1
print fixed-a fixed-b > $t/src/code.txt
newtest d fixed-d
out=$(red scripts/tests/d.test.sh); expect pass "red record for d" $? "$out"
g add -A && g commit -qm "d proved red but never fixed"
out=$(check); expect fail "proved test still failing at HEAD" $? "$out" "scripts/tests/d.test.sh"

g reset -q --hard HEAD~1
newtest e fixed-e mac
out=$(red scripts/tests/e.test.sh); expect pass "red record for e" $? "$out"
g add -A && g commit -qm "e proved red, in the Mac list only"
lists="scripts/gate/portable.txt scripts/gate/mac.txt"
out=$(check); expect fail "a Mac-list test still failing is caught where the Mac list runs" $? "$out" "scripts/tests/e.test.sh"
lists=scripts/gate/portable.txt
out=$(check); expect pass "a Mac-list test is not run where only the portable list runs" $? "$out"

g reset -q --hard HEAD~1
base=$(git -C $t rev-parse HEAD)
newtest f fixed-f
print fixed-a fixed-b fixed-f > $t/src/code.txt
g add -A && g commit -qm "f without proof"
rm -f $t/.tdd/checked
out=$(check); expect fail "with no marker and no green commits nothing is checked, and the gate fails" $? "$out" "nothing checked"
actions=true
out=$(check); expect fail "in a workflow with no green commits nothing is checked, and the gate fails" $? "$out" "nothing checked"
actions=
green=1111111111111111111111111111111111111111
out=$(check); expect fail "green commits of which none is in the clone check nothing and are named" $? "$out" "1111111111111111111111111111111111111111"
[[ ! -f $t/.tdd/checked && $(cat $t/.tdd/range) == "nothing checked"* ]] || { print "FAIL: unknown green commits moved the marker or were reported as a checked range"; fail=1 }
actions=true
green=$base
out=$(check); expect fail "CI checks the commits after the last green head, with no marker" $? "$out" "scripts/tests/f.test.sh"
print later > $t/src/later.txt
g add -A && g commit -qm "later change on top of f"
out=$(check); expect fail "every commit after the green head is checked, not only the newest" $? "$out" "scripts/tests/f.test.sh"
[[ $(cat $t/.tdd/range) == "CI's range"* ]] || { print "FAIL: the range note does not name CI's range"; fail=1 }
actions=
green=
print -r -- "print AMR_TDD_GREEN=$base" > $t/.git/ask-green.sh
print -r -- 'print -u2 "ci-last-green: GitHub did not list the green Gate runs"; exit 1' > $t/.git/ask-refused.sh
rm -f $t/.tdd/checked
out=$(check); expect fail "the local gate with no answer from GitHub and no marker checks nothing" $? "$out" "nothing checked"
git -C $t rev-parse HEAD > $t/.tdd/checked
out=$(check); expect pass "the local gate with no answer from GitHub checks the commits after its marker" $? "$out" "only the commits since the last local pass"
out=$(AMR_TDD_ASK="zsh $t/.git/ask-green.sh" check); expect fail "the local gate asks GitHub for CI's range and checks every commit after the green runs, also those before its own marker" $? "$out" "scripts/tests/f.test.sh"
[[ $out == *"checked CI's range"* && $(cat $t/.tdd/range) == "CI's range"* ]] || { print -r -- "FAIL: the local gate does not say it checked CI's range: $out"; fail=1 }
out=$(AMR_TDD_ASK="zsh $t/.git/ask-refused.sh" check); expect pass "when GitHub cannot be asked the local gate checks only its own range" $? "$out" "GitHub did not list the green Gate runs"
[[ $(cat $t/.tdd/range) == "only the commits since the last local pass"* ]] || { print -r -- "FAIL: the range note does not say only the local range was checked"; fail=1 }

g reset -q --hard $base
print -r -- '#!/bin/zsh
grep -q fixed-g ${0:A:h}/../../src/code.txt' > $t/scripts/tests/g.test.sh
out=$(red scripts/tests/g.test.sh); expect pass "red record for g" $? "$out"
print -r -- fixed-a fixed-b fixed-g > $t/src/code.txt
g add -A && g commit -qm "g fixed but its test is in no list"
green=$base
out=$(check); expect fail "a test in no step list never runs" $? "$out" "in no gate step list"
green=
mkdir -p $t/scripts/tests
print -r -- '#!/bin/zsh
scripts/guard-not-written-yet.sh || exit 1' > $t/scripts/tests/missing.test.sh
out=$(red scripts/tests/missing.test.sh); expect fail "red refuses a test that only fails because a script is missing" $? "$out" "not on a missing script"
rm $t/scripts/tests/missing.test.sh
print -r -- '#!/bin/zsh
if [[ 1 -eq 1 ]]; then
  print unfinished' > $t/scripts/tests/unparsed.test.sh
out=$(red scripts/tests/unparsed.test.sh); expect fail "red refuses a test that does not parse" $? "$out" "does not parse"
[[ -n $(grep -lE 'missing.test.sh|unparsed.test.sh' $t/.tdd/red/*.txt(N) </dev/null) ]] && { print "FAIL: a test that never reached its checks got a red record"; fail=1 }
rm -f $t/scripts/tests/unparsed.test.sh

g reset -q --hard $base
newtest k fixed-a
g add -A && g commit -qm "k pins what code.txt already does"
green=$base
out=$(check); expect pass "a commit that only adds a test for existing behavior needs no red proof" $? "$out" "changes tests and no code"
green=

g reset -q --hard $base
newtest h fixed-h
print fixed-a fixed-b fixed-h > $t/src/code.txt
g add -A && g commit -qm "h without proof, on a branch whose gate never passed"
g update-ref refs/remotes/origin/failed HEAD
print later > $t/src/later.txt
g add -A && g commit -qm "new branch from the failed one" -m "Not-a-bug: some owner words, a measure"
green=$base
rm -f $t/.tdd/checked
out=$(check); expect fail "a commit that sits on a branch whose gate never passed is checked" $? "$out" "scripts/tests/h.test.sh"
[[ $out == *"Not-a-bug: some owner words"* ]] || { print -r -- "FAIL: a Not-a-bug trailer is not shown in the check's log: $out"; fail=1 }
green="$(git -C $t rev-parse HEAD~1) 1111111111111111111111111111111111111111"
out=$(check); expect pass "commits under a green gate head are not checked again, and an unknown green head is ignored" $? "$out"
green=
green=
g update-ref -d refs/remotes/origin/failed

g reset -q --hard $base
if command -v swift >/dev/null 2>&1; then
  print -r -- '// swift-tools-version: 6.2
import PackageDescription
let package = Package(name: "Fixture", targets: [
  .target(name: "BackroomCore", path: "Backroom/Core"),
  .testTarget(name: "BackroomCoreTests", dependencies: ["BackroomCore"], path: "Tests/BackroomCoreTests"),
])' > $t/Package.swift
  mkdir -p $t/Backroom/Core $t/Tests/BackroomCoreTests
  print -r -- 'func answer() -> Int { 41 }' > $t/Backroom/Core/Answer.swift
  print -r -- 'import Testing
@testable import BackroomCore
struct AnswerTests {
  @Test func answerIsFortyTwo() { #expect(answer() == 42) }
}' > $t/Tests/BackroomCoreTests/AnswerTests.swift
  g add Package.swift Backroom && g commit -qm "answer with its bug" -m "No-test: the bug the next commit fixes"
  out=$(red Tests/BackroomCoreTests/AnswerTests.swift); expect pass "red record for a failing Core test" $? "$out"
  cat $t/.tdd/red/*.txt(N) </dev/null | grep -q 'Tests/BackroomCoreTests/AnswerTests.swift' || { print "FAIL: red record misses the Core test path"; fail=1 }
  cat $t/.tdd/red/*.txt(N) </dev/null | grep -q 'answer() → 41' || { print "FAIL: red record misses the Core test's failure"; fail=1 }
  print -r -- 'func answer() -> Int { 42 }' > $t/Backroom/Core/Answer.swift
  g add -A && g commit -qm "answer fixed with a Core test"
  out=$(red Tests/BackroomCoreTests/AnswerTests.swift); expect fail "red refuses a passing Core test" $? "$out" "not red"
  green=$base
  out=$(check); expect pass "Core test with matching red proof" $? "$out"
  print -r -- 'import Testing
@testable import BackroomCore
struct AnswerTests {
  @Test func answerIsFortyTwo() { #expect(answer() == 42) }
  @Test func answerIsEven() { #expect(answer() % 2 == 0) }
}' > $t/Tests/BackroomCoreTests/AnswerTests.swift
  print -r -- 'func answer() -> Int { 40 + 2 }' > $t/Backroom/Core/Answer.swift
  g add -A && g commit -qm "Core test grown with a code change and no proof"
  out=$(check); expect fail "Core test changed without red proof" $? "$out" "Tests/BackroomCoreTests/AnswerTests.swift"
  print -r -- 'import Testing
struct Elsewhere {
  @Test func nothing() { #expect(Bool(false)) }
}' > $t/Tests/BackroomCoreTests/Misnamed.swift
  out=$(red Tests/BackroomCoreTests/Misnamed.swift); expect fail "red refuses a Core file whose suite is not named after it" $? "$out" "struct Misnamed"
  print -r -- 'import Testing
struct Passing {
  @Test func fine() { #expect(Bool(true)) }
}' > $t/Tests/BackroomCoreTests/Unmatched.swift
  out=$(cd $t && zsh $here/test-run.sh Tests/BackroomCoreTests/Unmatched.swift 2>&1); expect fail "a Core file whose suite runs no test fails its run" $? "$out" "no test ran"
  rm $t/Tests/BackroomCoreTests/Unmatched.swift $t/Tests/BackroomCoreTests/Misnamed.swift
  print -r -- 'import Testing
@testable import BackroomCore
struct UnbuiltTests {
  @Test func usesMissing() { #expect(notWrittenYet() == 1) }
}' > $t/Tests/BackroomCoreTests/UnbuiltTests.swift
  out=$(red Tests/BackroomCoreTests/UnbuiltTests.swift); expect fail "red refuses a Core test that does not compile" $? "$out" "must compile"
  [[ -n $(grep -l 'UnbuiltTests' $t/.tdd/red/*.txt(N) </dev/null) ]] && { print "FAIL: a test that does not compile got a red record"; fail=1 }
  rm $t/Tests/BackroomCoreTests/UnbuiltTests.swift
  green=
else
  $here/skip-step.sh "tdd-check test: no swift, Core test cases skipped" || fail=1
fi

g reset -q --hard $base
green=$base
print -r -- '#!/bin/zsh
exit 0' > $t/scripts/tests/a.test.sh
g add -A && g commit -qm "a gutted"
out=$(check); expect fail "a tests-only commit that removes lines of a test needs a Test-edit naming it" $? "$out" "scripts/tests/a.test.sh"
g commit -q --amend -m "a gutted" -m "Test-edit: reworded"
out=$(check); expect fail "a Test-edit that names another file does not cover a weakened test" $? "$out" "scripts/tests/a.test.sh"
g commit -q --amend -m "a gutted" -m "Test-edit: a.test.sh checked nothing the gate needs"
out=$(check); expect pass "a Test-edit naming the weakened test lets it through" $? "$out" "a.test.sh checked nothing"

g reset -q --hard $base
newtest m fixed-a
g add -A && g commit -qm "m adds a test only"
out=$(check); expect pass "a tests-only commit that only adds needs no proof" $? "$out" "changes tests and no code"
[[ $out == *"are the proof"* ]] && { print -r -- "FAIL: the check claims mutation rows are a proof where there are none: $out"; fail=1 }

g reset -q --hard $base
g rm -q scripts/tests/b.test.sh
grep -vx 'scripts/tests/b.test.sh' $t/scripts/gate/portable.txt > $t/list.tmp && mv $t/list.tmp $t/scripts/gate/portable.txt
g add -A && g commit -qm "b deleted"
out=$(check); expect fail "deleting a test needs a Test-edit naming it" $? "$out" "b.test.sh"
g commit -q --amend -m "b deleted" -m "Test-edit: b.test.sh replaced by a type"
out=$(check); expect pass "a deleted test named by a Test-edit passes" $? "$out"

g reset -q --hard $base
g mv scripts/tests/a.test.sh scripts/tests/a2.test.sh
sed -i.bak 's#^scripts/tests/a.test.sh$#scripts/tests/a2.test.sh#' $t/scripts/gate/portable.txt && rm -f $t/scripts/gate/portable.txt.bak
g add -A && g commit -qm "a renamed"
out=$(check); expect fail "renaming a test needs a Test-edit naming it" $? "$out" "a.test.sh"

g reset -q --hard $base
grep -vx 'scripts/tests/a.test.sh' $t/scripts/gate/portable.txt > $t/list.tmp && mv $t/list.tmp $t/scripts/gate/portable.txt
g add -A && g commit -qm "a dropped from the list"
out=$(check); expect fail "removing a step-list line needs a Test-edit naming the step" $? "$out" "a.test.sh"

g reset -q --hard $base
print -r -- "file	original	replacement	suite	why
Backroom/Core/X.swift	a	b	XTests	one
Backroom/Core/X.swift	c	d	XTests	two" > $t/scripts/mutations.tsv
g add -A && g commit -qm "rows added"
mid=$(git -C $t rev-parse HEAD)
print -r -- "file	original	replacement	suite	why
Backroom/Core/X.swift	a	b	XTests	one" > $t/scripts/mutations.tsv
g add -A && g commit -qm "a row deleted"
green=$mid
out=$(check); expect fail "deleting a mutation row needs a Test-edit naming mutations.tsv" $? "$out" "mutations.tsv"
g commit -q --amend -m "a row deleted" -m "Test-edit: mutations.tsv row two was equivalent"
out=$(check); expect pass "a deleted row named by a Test-edit passes" $? "$out"
green=$base

g reset -q --hard $base
print -r -- "scripts/tdd-check.sh" >> $t/scripts/gate/portable.txt
g add -A && g commit -qm "tdd-check listed"
mid=$(git -C $t rev-parse HEAD)
grep -vx 'scripts/tdd-check.sh' $t/scripts/gate/portable.txt > $t/list.tmp && mv $t/list.tmp $t/scripts/gate/portable.txt
g add -A && g commit -qm "tdd-check dropped" -m "Test-edit: tdd-check.sh not needed"
green=$mid
out=$(check); expect fail "no trailer lets a commit drop the test-first check from the step lists" $? "$out" "tdd-check.sh"
green=$base

g reset -q --hard $base
mkdir -p $t/Packages/Kit/Tests/KitTests
print -r -- 'final class KitTests {}' > $t/Packages/Kit/Tests/KitTests/KitTests.swift
print fixed-a fixed-b changed > $t/src/code.txt
g add -A && g commit -qm "kit test with a code change and no proof"
out=$(check); expect fail "a package test changed with code needs a red proof or a Test-edit" $? "$out" "KitTests.swift"
green=

g reset -q --hard $base
green=$base
mkdir -p $t/Backroom
print -r -- 'let x = 1' > $t/Backroom/X.swift
g add -A && g commit -qm "app code with no test and no trailer"
out=$(check); expect fail "a commit that changes app code needs a test or a No-test line" $? "$out" "No-test"
g commit -q --amend -m "app code with no test and no trailer" -m "No-test: a rename only"
out=$(check); expect pass "app code with a No-test line passes" $? "$out" "No-test: a rename only"
[[ $out == *"fixed a bug"* ]] && { print -r -- "FAIL: a No-test line is reported as a bug fixed without a test, though the commit may fix no bug: $out"; fail=1 }

g reset -q --hard $base
newtest n fixed-n
print fixed-a fixed-b fixed-n > $t/src/code.txt
g add -A && g commit -qm "n with code and no proof" -m "Test-edit: something else entirely"
out=$(check); expect fail "a Test-edit that does not name the changed test does not excuse it" $? "$out" "n.test.sh"
g commit -q --amend -m "n with code and no proof" -m "Test-edit: n.test.sh cannot fail first"
out=$(check); expect pass "a Test-edit naming the changed test excuses it" $? "$out"

g reset -q --hard $base
mkdir -p $t/.github/workflows
print -r -- 'name: x' > $t/.github/workflows/x.yml
g add -A && g commit -qm "workflow edited"
nw=$(git -C $t rev-parse --short HEAD)
out=$(check); expect pass "a workflow edit passes" $? "$out" "$nw touches .github/workflows/x.yml"
green=

g reset -q --hard $base
green=$base
newtest p fixed-a
mkdir -p $t/scripts/tests/p
print -rl -- one two > $t/scripts/tests/p/expect.txt
g add -A && g commit -qm "p with a fixture"
print -rl -- one > $t/scripts/tests/p/expect.txt
g add -A && g commit -qm "fixture line dropped"
out=$(check); expect fail "a line removed from a test's fixture folder needs a Test-edit" $? "$out" "trailer that names p/expect.txt"
g commit -q --amend -m "fixture line dropped" -m "Test-edit: expect.txt, a line it no longer needs"
out=$(check); expect fail "a Test-edit naming only the fixture's file name, not its folder, does not excuse it" $? "$out" "p/expect.txt"
g commit -q --amend -m "fixture line dropped" -m "Test-edit: p/expect.txt, a line it no longer needs"
out=$(check); expect pass "a Test-edit naming the fixture's folder and file excuses it" $? "$out"
print -rl -- one three > $t/scripts/tests/p/expect.txt
print fixed-a fixed-b fixed-p > $t/src/code.txt
g add -A && g commit -qm "fixture and code changed, no proof"
out=$(check); expect fail "a fixture changed with code needs a red proof for its test" $? "$out" "scripts/tests/p.test.sh"

g reset -q --hard $base
green=$base
newtest q fixed-q
mkdir -p $t/scripts/tests/q
print -r -- data > $t/scripts/tests/q/data.txt
out=$(red scripts/tests/q.test.sh); expect pass "red records a proof while only the test and its fixture folder differ from HEAD" $? "$out"
print fixed-a fixed-b fixed-q > $t/src/code.txt
g add -A && g commit -qm "q fixed with its fixture"
out=$(check); expect pass "a proof made with the fixture folder covers the test and its folder" $? "$out"
print -r -- changed > $t/scripts/tests/q/data.txt
g add -A && g commit -q --amend -m "q fixed, fixture edited after the proof"
out=$(check); expect fail "a fixture edited after the red proof has no proof" $? "$out" "scripts/tests/q.test.sh"
green=

g reset -q --hard $base
green=$base
newtest r fixed-r
out=$(red scripts/tests/r.test.sh); expect pass "red record for r" $? "$out"
grep -q "^tree: $(git -C $t rev-parse HEAD^{tree})$" $t/.tdd/red/*.txt(N) || { print "FAIL: a red proof does not record the tree it was made against"; fail=1 }
print -r -- other > $t/src/other.txt
g add src/other.txt && g commit -qm "something else lands between the proof and the fix"
print fixed-a fixed-b fixed-r > $t/src/code.txt
g add -A && g commit -qm "r fixed on another parent than its proof"
out=$(check); expect fail "a proof made against another tree than the fix's parent does not count" $? "$out" "not made against"
g reset -q --hard HEAD~2
newtest r fixed-r
out=$(red scripts/tests/r.test.sh); expect pass "red record for r on the fix's parent" $? "$out"
print fixed-a fixed-b fixed-r > $t/src/code.txt
g add -A && g commit -qm "r fixed right on its proof's tree"
out=$(check); expect pass "a proof made against the fix's parent counts" $? "$out"
proof=$(grep -l 'scripts/tests/r.test.sh' $t/.tdd/red/*.txt(N) | head -1)
sed -i.bak '/^tree: /d' $proof && rm -f $proof.bak
print -r -- "head: 1111111111111111111111111111111111111111" >> $proof
out=$(check); expect fail "a proof that names neither a tree nor a parent in this clone does not count" $? "$out" "not made against"
green=

g reset -q --hard $base
mkdir -p $t/scripts/tests
print -r -- '#!/bin/zsh
print -r -- "FAIL the probe test does not build:"
print -r -- "scripts/tests/built/main.swift:3:5: error: cannot find '"'"'later'"'"' in scope"
exit 1' > $t/scripts/tests/built.test.sh
out=$(red scripts/tests/built.test.sh); expect fail "red refuses a test that fails only because it does not build" $? "$out" "does not build"
grep -l 'scripts/tests/built.test.sh' $t/.tdd/red/*.txt(N) </dev/null | grep -q . && { print "FAIL: a test that only failed to build got a red record"; fail=1 }
rm -f $t/scripts/tests/built.test.sh
print -r -- '#!/bin/zsh
print -r -- "FAIL: a token made outside the file did not fail with: inaccessible"
print -r -- "probe.swift:1:31: error: cannot find '"'"'Token'"'"' in scope"
exit 1' > $t/scripts/tests/named.test.sh
out=$(red scripts/tests/named.test.sh); expect pass "red accepts a named check that fails while quoting a compiler error" $? "$out"
rm -f $t/scripts/tests/named.test.sh

[[ $fail -eq 0 ]] && echo "tdd-check: ok"
exit $fail

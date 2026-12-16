#!/bin/zsh
here=${0:A:h}/..
t=$(mktemp -d); trap 'rm -rf $t' EXIT
fail=0
g() { git -C $t -c user.name=t -c user.email=t@t -c commit.gpgsign=false "$@" >/dev/null 2>&1 }
step() { (cd $t && AMR_TDD_ASK=false AMR_TDD_GREEN="$1" GITHUB_ACTIONS=true zsh $here/tdd-check-green.sh 2>&1) }
expect() {
  local want=$1 name=$2 code=$3 out=$4 must=$5
  if [[ $want == pass && $code -ne 0 ]] || [[ $want == fail && $code -eq 0 ]]; then
    print -r -- "FAIL: $name: expected $want, got exit $code: $out"; fail=1
  elif [[ -n $must && $out != *$must* ]]; then
    print -r -- "FAIL: $name: output lacks '$must': $out"; fail=1
  else
    print -r -- "ok: $name"
  fi
}

g init -q
mkdir -p $t/scripts/gate $t/Backroom
print -r -- "readme" > $t/README.md
g add -A; g commit -q -m "before any check"
nocheck=$(git -C $t rev-parse HEAD)
cp $here/tdd-check.sh $here/tdd-hash.sh $t/scripts/
print -rl -- scripts/tdd-check.sh scripts/tests-listed.sh scripts/mutations-rows.sh > $t/scripts/gate/portable.txt
print -r -- "let a = 1" > $t/Backroom/App.swift
g add -A; g commit -q -m "green" -m "No-test: scratch"
green=$(git -C $t rev-parse HEAD)

print -r -- "let a = 2" > $t/Backroom/App.swift
g add -A; g commit -q -m "a normal fix" -m "No-test: scratch"
normal=$(git -C $t rev-parse HEAD)
out=$(step $green); code=$?
expect pass "a normal commit passes the green commit's check" $code "$out" "tdd: checked"
expect pass "the step names the green commit it took" $code "$out" "test-first check from $green"

out=$(step "$green $normal"); code=$?
expect pass "the newest green ancestor is taken, not the first given" $code "$out" "test-first check from $normal"

print -r -- "#!/bin/zsh
exit 0" > $t/scripts/tdd-check.sh
print -r -- "let a = 3" > $t/Backroom/App.swift
g add -A; g commit -q -m "guts the check and changes app code with no test"
gut=$(git -C $t rev-parse --short=8 HEAD)
out=$(AMR_GATE_LISTS=scripts/gate/portable.txt AMR_TDD_ROOT=$t AMR_TDD_GREEN=$green zsh $t/scripts/tdd-check.sh 2>&1); code=$?
expect pass "the gutted check at HEAD passes (what the step is for)" $code "$out"
out=$(step "$green $normal"); code=$?
expect fail "the green commit's check stops a commit that guts tdd-check.sh" $code "$out" "changes app code (Backroom/App.swift) with no test"
expect fail "the step lists a commit that touches the check itself" $code "$out" "tdd-check-green: $gut touches scripts/tdd-check.sh"

out=$(step $nocheck); code=$?
expect fail "no green ancestor with a check fails" $code "$out" "no green commit"

out=$(step 0000000000000000000000000000000000000000); code=$?
expect fail "a green id that is no commit here fails" $code "$out" "no green commit"

print -r -- "echo silent" > $t/scripts/tdd-check.sh
g add -A; g commit -q -m "a check that prints no range line" -m "No-test: scratch"
silent=$(git -C $t rev-parse HEAD)
print -r -- "x" >> $t/README.md
g add -A; g commit -q -m "after the silent check"
out=$(step $silent); code=$?
expect fail "a green check that prints no 'tdd: checked' line fails" $code "$out" "tdd: checked"

g checkout -q -b side $normal
print -r -- "let b = 1" > $t/Backroom/Side.swift
g add -A; g commit -q -m "green on the side" -m "No-test: scratch"
sidegreen=$(git -C $t rev-parse HEAD)
g checkout -q -
print -r -- "#!/bin/zsh
print -r -- 'tdd: checked nothing'
exit 0" > $t/scripts/tdd-check.sh
print -r -- "y" >> $t/README.md
g add -A; g commit -q -m "a lax check, green on the main line" -m "No-test: scratch"
maingreen=$(git -C $t rev-parse HEAD)
g merge -q --no-edit side
print -r -- "let a = 4" > $t/Backroom/App.swift
g add -A; g commit -q -m "app code with no test after the merge"
out=$(step "$green $maingreen $sidegreen"); code=$?
expect fail "after a merge the check runs from each nearest green ancestor" $code "$out" "test-first check from $sidegreen"
expect fail "after a merge the lax side's check runs too" $code "$out" "test-first check from $maingreen"
expect fail "the strict side's check stops the commit after the merge" $code "$out" "changes app code (Backroom/App.swift) with no test"
g checkout -q -b hashorder $normal
greens=()
n=0
while :; do
  (( n++ ))
  print -r -- "let h = $n" > $t/Backroom/Hash.swift
  g add -A; g commit -q -m "green $n" -m "No-test: scratch"
  greens+=($(git -C $t rev-parse HEAD))
  (( ${#greens} >= 3 )) || continue
  sorted=(${(o)greens})
  [[ $greens[-1] != $sorted[1] && $greens[-1] != $sorted[-1] ]] && break
done
newest=$greens[-1]
print -r -- "z" >> $t/README.md
g add -A; g commit -q -m "after the hash-order greens" -m "No-test: scratch"
out=$(step "${(O)greens}"); code=$?
expect pass "with green ids whose hash order is not history order, the newest is taken" $code "$out" "test-first check from $newest"
for old in ${greens[1,-2]}; do
  [[ $out == *"test-first check from $old"* ]] && { print -r -- "FAIL: an older green commit $old was taken although $newest descends from it: $out"; fail=1 }
done
out=$(step "${(o)greens}"); code=$?
expect pass "green ids given in hash order still take the newest" $code "$out" "test-first check from $newest"
exit $fail

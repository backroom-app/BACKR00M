#!/bin/zsh
root=${AMR_TDD_ROOT:-${0:A:h}/..}
cd $root || exit 1
head=$(git rev-parse HEAD 2>/dev/null) || exit 0
mkdir -p .tdd
lists=(${=AMR_GATE_LISTS:?run through gate.sh, which names the step lists for this machine})
given=(${=AMR_TDD_GREEN:-})
source="the green commits it was given"
why="the workflow gave no green commits"
if (( ! ${#given} )) && [[ -z ${GITHUB_ACTIONS:-} ]]; then
  repo=${GITHUB_REPOSITORY:-$(git remote get-url origin 2>/dev/null | sed -E 's#\.git$##; s#.*[/:]([^/]+/[^/]+)$#\1#')}
  asked=$(GITHUB_REPOSITORY=$repo GH_TOKEN=${GH_TOKEN:-$(gh auth token 2>/dev/null)} ${=AMR_TDD_ASK:-sh ${0:A:h}/ci-last-green.sh} 2>&1)
  if [[ $? -eq 0 && $asked == AMR_TDD_GREEN=* ]]; then
    given=(${=asked#AMR_TDD_GREEN=})
    source="every green Gate run GitHub listed"
  else
    why="GitHub could not be asked (${${asked//$'\n'/ }[1,200]})"
  fi
fi
green=()
for g in $given; do git cat-file -e "$g^{commit}" 2>/dev/null && green+=($g); done
found=${#green}
starts=()
for s in $(sed 's/#.*//' .tdd/start 2>/dev/null); do
  [[ $s =~ '^[0-9a-f]{40}$' ]] && git merge-base --is-ancestor $s $head 2>/dev/null && starts+=($s)
done
(( ${#starts} )) && green+=($starts) && source="$source, and the committed start .tdd/start"
base=${AMR_TDD_BASE-origin/claude/build-dec14}
if [[ -n $base ]] && tip=$(git rev-parse -q --verify "$base^{commit}") && ! git merge-base --is-ancestor $head $tip; then
  mb=$(git merge-base $head $tip) && green+=($mb) && source="$source, and the merge base with $base (only this branch's own commits)"
fi
say() { print -r -- "tdd: checked $1"; print -r -- "$1" > .tdd/range }
if (( ${#green} )); then
  range=($head --not $green)
  say "CI's range: the commits after $found green commits ($source)"
elif (( ${#given} )); then
  say "nothing checked: none of $source is a commit in this clone (${given})"
  exit 1
else
  marker=$(cat .tdd/checked 2>/dev/null)
  if [[ -z $marker ]] || ! git merge-base --is-ancestor $marker $head 2>/dev/null; then
    say "nothing checked: $why, and this clone has no earlier local pass under HEAD to start from (give AMR_TDD_GREEN the full id of a commit to check from)"
    exit 1
  fi
  range=($marker..$head)
  say "only the commits since the last local pass, because $why"
fi
fail=0
typeset -A seen
required=(scripts/tdd-check.sh scripts/tests-listed.sh scripts/mutations-rows.sh)
testpaths=('scripts/tests/*.test.sh' ':(glob)scripts/tests/*/**' 'Tests/BackroomCoreTests/*.swift' ':(glob)Packages/*/Tests/**/*.swift')
source ${0:A:h}/tdd-hash.sh
shown() {
  [[ $1 == scripts/tests/*/* ]] && { print -r -- ${1#scripts/tests/}; return }
  print -r -- ${1:t}
}
named() {
  local f=${1:t} e
  [[ $1 == scripts/tests/*/* ]] && f=${1#scripts/tests/}
  for e in $edits; do
    [[ $e == *$f* ]] && return 0
    [[ $f == *.swift && $e == *${f%.swift}* ]] && return 0
  done
  return 1
}
for c in $(git rev-list --reverse --no-merges $range); do
  short=$(git rev-parse --short $c)
  body=$(git log -1 --format=%B $c)
  why=$(print -r -- "$body" | sed -n 's/^No-test:[[:space:]]*//p' | head -1)
  [[ -n $why ]] && print -r -- "tdd: $short No-test: $why"
  for trailer in Test-edit Not-a-bug; do
    print -r -- "$body" | sed -n "s/^$trailer:[[:space:]]*//p" | while IFS= read -r said; do
      print -r -- "tdd: $short $trailer: $said"
    done
  done
  edits=(${(f)"$(print -r -- "$body" | sed -n 's/^Test-edit:[[:space:]]*//p')"})
  weak=()
  if git rev-parse -q --verify "$c^" >/dev/null; then
    git diff --name-status -M $c^ $c -- $testpaths | while IFS=$'\t' read -r st a b; do
      case $st in
        D*|R*) weak+=($a) ;;
        M*) git diff $c^ $c -- $a | grep -q '^-[^-]' && weak+=($a) ;;
      esac
    done
    git diff -U0 $c^ $c -- 'scripts/gate/*.txt' | grep '^-[^-]' | while IFS= read -r line; do
      step=${${line#-}##* }
      [[ -n $step ]] || continue
      if (( ${required[(Ie)$step]} )); then
        print -r -- "tdd: $short removes $step from a step list; no trailer allows that (the test-first, tests-listed and mutation-row checks always run)"
        fail=1; continue
      fi
      weak+=($step)
    done
    git diff -U0 $c^ $c -- scripts/mutations.tsv | grep -q '^-[^-]' && weak+=(scripts/mutations.tsv)
  fi
  for w in $weak; do
    if named $w; then print -r -- "tdd: $short removes or weakens $w (named by its Test-edit)"; continue; fi
    print -r -- "tdd: commit $short ($(git log -1 --format=%s $c)) deletes, renames, removes lines from or unlists $w. Say why in a 'Test-edit: <why>' trailer that names $(shown $w)."
    fail=1
  done
  git diff-tree --root --no-commit-id --name-only -r $c -- .github gate.sh scripts/gate | while IFS= read -r touched; do
    print -r -- "tdd: $short touches $touched"
  done
  tests=()
  for p in ${(f)"$(git diff-tree --root --no-commit-id --name-only -r --diff-filter=AMD $c -- $testpaths)"}; do
    p=$(tdd_driver $p)
    [[ -n $p ]] && git cat-file -e "$c:$p" 2>/dev/null && (( ! ${tests[(Ie)$p]} )) && tests+=($p)
  done
  if [[ ${#tests} -eq 0 ]]; then
    app=$(git diff-tree --root --no-commit-id --name-only -r $c -- Backroom | head -1)
    if [[ -n $app && -z $why ]]; then
      print -r -- "tdd: commit $short ($(git log -1 --format=%s $c)) changes app code ($app) with no test. Add a test proven red first, or a 'No-test: <why>' trailer."
      fail=1
    fi
    continue
  fi
  code=$(git diff-tree --root --no-commit-id --name-only -r $c -- . ':!scripts/tests/*' ':!Tests/*' ':!Packages/*/Tests/*' ':!scripts/mutations.tsv' ':!scripts/gate/*' ':!.tdd/*' ':!docs/*' ':!*.md' | head -1)
  if [[ -z $code ]]; then
    print -r -- "tdd: $short changes tests and no code, so what it adds needs no red proof"
    for p in $tests; do seen[$p]=1; done
    continue
  fi
  edit=$(print -r -- "$body" | sed -n 's/^Test-edit:[[:space:]]*//p' | head -1)
  for p in $tests; do
    seen[$p]=1
    h=$(tdd_hash $p $c)
    git cat-file -e "$c^:$p" 2>/dev/null && [[ $(tdd_hash $p $c^) == $h ]] && continue
    if [[ -f .tdd/red/$h.txt ]]; then
      made=$(sed -n 's/^tree: //p' .tdd/red/$h.txt | head -1)
      [[ -n $made ]] || made=$(git rev-parse -q --verify "$(sed -n 's/^head: //p' .tdd/red/$h.txt | head -1)^{tree}" 2>/dev/null)
      [[ -n $made && $made == $(git rev-parse "$c^^{tree}") ]] && continue
      print -r -- "tdd: commit $short ($(git log -1 --format=%s $c)) has a red proof for $p that was not made against its parent's tree (proof: ${made:-no tree or parent in this clone}). Run scripts/tdd-red.sh $p again on the commit's parent."
      fail=1; continue
    fi
    if named $p; then print -r -- "tdd: $short changed $p without a red proof (named by its Test-edit)"; continue; fi
    print -r -- "tdd: commit $short ($(git log -1 --format=%s $c)) adds or changes $p${$(tdd_folder $p):+ or its folder} with no red proof for that exact version. Run scripts/tdd-red.sh $p before the fix (with the bug still there), commit .tdd/red/, or add a 'Test-edit: <why>' trailer that names ${p:t} if the change can't fail first."
    fail=1
  done
done
for p in ${(k)seen}; do
  [[ -f $p ]] || continue
  [[ $p == Tests/BackroomCoreTests/* || $p == Packages/* ]] && continue
  if ! awk -v p=$p '$NF == p { found = 1 } END { exit !found }' $lists 2>/dev/null; then
    awk -v p=$p '$NF == p { found = 1 } END { exit !found }' scripts/gate/*.txt 2>/dev/null && continue
    print -r -- "tdd: $p is in no gate step list (scripts/gate/*.txt), so it never runs. Add it to the list of the machine it runs on."
    fail=1; continue
  fi
  out=$(zsh $p 2>&1) && continue
  print -r -- "tdd: $p fails at HEAD:"; print -r -- "$out" | tail -10
  fail=1
done
[[ $fail -eq 0 ]] && print -r -- $head > .tdd/checked
exit $fail

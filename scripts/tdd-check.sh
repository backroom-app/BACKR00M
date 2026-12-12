#!/bin/zsh
root=${AMR_TDD_ROOT:-${0:A:h}/..}
cd $root || exit 1
head=$(git rev-parse HEAD 2>/dev/null) || exit 0
mkdir -p .tdd
lists=(${=AMR_GATE_LISTS:?run through gate.sh, which names the step lists for this machine})
green=()
for g in ${=AMR_TDD_GREEN:-}; do git cat-file -e "$g^{commit}" 2>/dev/null && green+=($g); done
if (( ${#green} )); then
  range=($head --not $green)
elif [[ -n $AMR_TDD_SINCE ]]; then
  if git merge-base --is-ancestor $AMR_TDD_SINCE $head 2>/dev/null; then
    range=($AMR_TDD_SINCE..$head)
  else
    others=(${(f)"$(git for-each-ref --format='%(refname)' refs/remotes | grep -v '/HEAD$' | grep -vxF "refs/remotes/origin/${AMR_TDD_BRANCH:-}")"})
    range=($head --not $others)
  fi
else
  marker=$(cat .tdd/checked 2>/dev/null)
  if [[ -z $marker ]] || ! git merge-base --is-ancestor $marker $head 2>/dev/null; then
    print -r -- $head > .tdd/checked; exit 0
  fi
  range=($marker..$head)
fi
fail=0
typeset -A seen
for c in $(git rev-list --reverse --no-merges $range); do
  short=$(git rev-parse --short $c)
  body=$(git log -1 --format=%B $c)
  why=$(print -r -- "$body" | sed -n 's/^No-test:[[:space:]]*//p' | head -1)
  [[ -n $why ]] && print -r -- "tdd: $short fixed a bug without a test: $why"
  for trailer in Test-edit Not-a-bug; do
    print -r -- "$body" | sed -n "s/^$trailer:[[:space:]]*//p" | while IFS= read -r said; do
      print -r -- "tdd: $short $trailer: $said"
    done
  done
  tests=(${(f)"$(git diff-tree --root --no-commit-id --name-only -r --diff-filter=AM $c -- 'scripts/tests/*.test.sh' 'Tests/BackroomCoreTests/*.swift')"})
  [[ ${#tests} -eq 0 ]] && continue
  code=$(git diff-tree --root --no-commit-id --name-only -r $c -- . ':!scripts/tests/*' ':!Tests/*' ':!Packages/*/Tests/*' ':!scripts/mutations.tsv' ':!scripts/gate/*' ':!.tdd/*' ':!docs/*' ':!*.md' | head -1)
  if [[ -z $code ]]; then
    print -r -- "tdd: $short changes tests and no code, so it needs no red proof (its rows in scripts/mutations.tsv are the proof)"
    for p in $tests; do seen[$p]=1; done
    continue
  fi
  edit=$(print -r -- "$body" | sed -n 's/^Test-edit:[[:space:]]*//p' | head -1)
  for p in $tests; do
    seen[$p]=1
    [[ $(git rev-parse -q --verify "$c^:$p" 2>/dev/null) == $(git rev-parse "$c:$p") ]] && continue
    h=$(git show $c:$p | shasum -a 256 | cut -d' ' -f1)
    [[ -f .tdd/red/$h.txt ]] && continue
    if [[ -n $edit ]]; then print -r -- "tdd: $short changed $p without a red proof (under its Test-edit)"; continue; fi
    print -r -- "tdd: commit $short ($(git log -1 --format=%s $c)) adds or changes $p with no red proof for that exact version. Run scripts/tdd-red.sh $p before the fix (with the bug still there), commit .tdd/red/, or add a 'Test-edit: <why>' trailer if the change can't fail first."
    fail=1
  done
done
for p in ${(k)seen}; do
  [[ -f $p ]] || continue
  [[ $p == Tests/BackroomCoreTests/* ]] && continue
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

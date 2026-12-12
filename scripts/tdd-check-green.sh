#!/bin/zsh
root=$PWD
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
ancestors=()
for g in ${=AMR_TDD_GREEN}; do
  git cat-file -e "${g}^{commit}" 2>/dev/null || continue
  git merge-base --is-ancestor "$g" HEAD 2>/dev/null && ancestors+=($(git rev-parse "$g"))
done
checked=()
for c in $ancestors; do
  git cat-file -e "${c}:scripts/tdd-check.sh" 2>/dev/null && checked+=($c)
done
nearest=()
for a in $checked; do
  below=0
  for b in $checked; do
    [[ $a == $b ]] && continue
    git merge-base --is-ancestor $a $b && { below=1; break }
  done
  (( below )) || nearest+=($a)
done
if (( ! ${#nearest} )); then
  print -r -- "no green commit under HEAD has a test-first check (green commits given: ${AMR_TDD_GREEN:-none})"
  exit 1
fi
code=0
for picked in $nearest; do
  print -r -- "test-first check from $picked"
  rm -rf $tmp/scripts $tmp/out
  git archive $picked scripts | tar -x -C $tmp || { print -r -- "could not take scripts/ from $picked"; exit 1 }
  rm -f .tdd/checked
  AMR_TDD_ROOT=$root AMR_GATE_LISTS=scripts/gate/portable.txt zsh $tmp/scripts/tdd-check.sh > $tmp/out 2>&1
  (( $? )) && code=1
  cat $tmp/out
  git diff-tree --name-only -r --stdin -- .github gate.sh scripts/gate 'scripts/tdd-*.sh' 'scripts/tests/tdd-*' \
    < <(git rev-list --reverse $picked..HEAD) 2>/dev/null | while IFS= read -r line; do
    [[ $line =~ '^[0-9a-f]{40}$' ]] && { short=${line[1,8]}; continue }
    print -r -- "tdd-check-green: $short touches $line"
  done
  if ! grep -q '^tdd: checked' $tmp/out; then
    print -r -- "the test-first check of $picked printed no 'tdd: checked' line, so it checked nothing"
    code=1
  fi
done
exit $code

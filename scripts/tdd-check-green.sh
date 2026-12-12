#!/bin/zsh
root=$PWD
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
ancestors=()
for g in ${=AMR_TDD_GREEN}; do
  git cat-file -e "${g}^{commit}" 2>/dev/null || continue
  git merge-base --is-ancestor "$g" HEAD 2>/dev/null && ancestors+=($(git rev-parse "$g"))
done
picked=
if (( ${#ancestors} )); then
  for c in $(git rev-list --topo-order HEAD); do
    (( ${ancestors[(Ie)$c]} )) || continue
    git cat-file -e "${c}:scripts/tdd-check.sh" 2>/dev/null && { picked=$c; break }
  done
fi
if [[ -z $picked ]]; then
  print -r -- "no green commit under HEAD has a test-first check (green commits given: ${AMR_TDD_GREEN:-none})"
  exit 1
fi
print -r -- "test-first check from $picked"
git archive $picked scripts | tar -x -C $tmp || { print -r -- "could not take scripts/ from $picked"; exit 1 }
rm -f .tdd/checked
AMR_TDD_ROOT=$root AMR_GATE_LISTS=scripts/gate/portable.txt zsh $tmp/scripts/tdd-check.sh > $tmp/out 2>&1
code=$?
cat $tmp/out
git diff-tree --name-only -r --stdin -- .github gate.sh scripts/gate 'scripts/tdd-*.sh' 'scripts/tests/tdd-*' \
  < <(git rev-list --reverse $picked..HEAD) 2>/dev/null | while IFS= read -r line; do
  [[ $line =~ '^[0-9a-f]{40}$' ]] && { short=${line[1,8]}; continue }
  print -r -- "tdd-check-green: $short touches $line"
done
if ! grep -q '^tdd: checked' $tmp/out; then
  print -r -- "the test-first check of $picked printed no 'tdd: checked' line, so it checked nothing"
  exit 1
fi
exit $code

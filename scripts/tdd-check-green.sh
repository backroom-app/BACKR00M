#!/bin/zsh
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
for g in ${=AMR_TDD_GREEN}; do
  git merge-base --is-ancestor "$g" HEAD || continue
  git show "${g}:scripts/tdd-check.sh" > "$tmp/tdd-check-green.sh" 2>/dev/null || continue
  echo "test-first check from $g"
  rm -f .tdd/checked
  AMR_GATE_LISTS=scripts/gate/portable.txt zsh "$tmp/tdd-check-green.sh"
  exit $?
done
echo "no green commit under HEAD has a test-first check yet"

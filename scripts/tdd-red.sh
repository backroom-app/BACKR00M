#!/bin/zsh
root=${AMR_TDD_ROOT:-${0:A:h}/..}
cd $root || exit 1
test=$1
[[ -f $test ]] || { print -r -- "usage: scripts/tdd-red.sh scripts/tests/<name>.test.sh"; exit 2 }
out=$(zsh $test 2>&1); code=$?
if [[ $code -eq 0 ]]; then
  print -r -- "not red: $test passes, so it doesn't catch the bug. Make it fail for the bug first."; exit 1
fi
h=$(shasum -a 256 < $test | cut -d' ' -f1)
mkdir -p .tdd/red
{
  print -r -- "test: $test"
  print -r -- "time: $(date -u +%Y-%m-%dT%H:%M:%SZ)"
  print -r -- "head: $(git rev-parse HEAD 2>/dev/null)"
  print -r -- "exit: $code"
  print -r -- "failure:"
  print -r -- "$out" | tail -40
} > .tdd/red/$h.txt
print -r -- "red: $test fails (exit $code); proof saved in .tdd/red/$h.txt. Check the failure is the bug:"
print -r -- "$out" | tail -15

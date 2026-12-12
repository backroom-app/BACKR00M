#!/bin/zsh
root=${AMR_TDD_ROOT:-${0:A:h}/..}
cd $root || exit 1
test=$1
[[ -f $test ]] || { print -r -- "usage: scripts/tdd-red.sh scripts/tests/<name>.test.sh | Tests/BackroomCoreTests/<Name>.swift"; exit 2 }
source ${0:A:h}/tdd-hash.sh
folder=$(tdd_folder $test)
others=$(git status --porcelain --untracked-files=all 2>/dev/null | cut -c4- | sed 's/.* -> //' | grep -vxF -- "$test" | grep -vE '^(\.tdd/|scripts/gate/)' | { if [[ -n $folder ]]; then grep -vF -- "$folder/"; else cat; fi } | head -5)
if [[ -n $others ]]; then
  print -r -- "$others"
  print -r -- "not a red proof: files other than $test${folder:+ and $folder/} differ from HEAD. A proof runs the test against committed code: commit or set aside everything but the test, then run it again."; exit 2
fi
if [[ $test == scripts/tests/* ]]; then
  shell=$(head -1 $test | sed -nE 's|^#!.*/(env )?([a-z]+).*|\2|p')
  if ! syntax=$(${shell:-zsh} -n $test 2>&1); then
    print -r -- "$syntax"
    print -r -- "not red: $test does not parse (${shell:-zsh} -n). A red proof must come from the test's own checks failing."; exit 2
  fi
fi
out=$(zsh ${0:A:h}/test-run.sh $test 2>&1); code=$?
[[ $code -eq 2 && $test != scripts/tests/* ]] && { print -r -- "$out"; exit 2 }
missing=$(print -r -- "$out" | grep -iE '(no such file or directory|command not found|permission denied): ' | head -3)
if [[ $code -eq 126 || $code -eq 127 || -n $missing ]]; then
  print -r -- "$out" | tail -5
  print -r -- "not red: $test stopped with exit $code (a command it runs is missing or cannot run). A guard's test must fail on a planted violation, not on a missing script."; exit 2
fi
named=$(print -r -- "$out" | grep -E '^FAIL' | grep -v 'does not build')
built=$(print -r -- "$out" | grep -E 'does not build|\.swift:[0-9]+:[0-9]+: error:' | head -3)
if [[ $code -ne 0 && -n $built && -z $named ]]; then
  print -r -- "$built"
  print -r -- "not red: $test does not build, so no check of it ran. A red proof must fail by a named check against the unfixed code: make the test build there (for a case that does not exist yet, check for it by name), then run it again."; exit 2
fi
if [[ $code -eq 0 ]]; then
  print -r -- "$out" | tail -5
  print -r -- "not red: $test passes, so it doesn't catch the bug. Make it fail for the bug first."; exit 1
fi
h=$(tdd_hash $test)
mkdir -p .tdd/red
{
  print -r -- "test: $test"
  print -r -- "time: $(date -u +%Y-%m-%dT%H:%M:%SZ)"
  print -r -- "tree: $(git rev-parse HEAD^{tree} 2>/dev/null)"
  print -r -- "exit: $code"
  print -r -- "failure:"
  print -r -- "$out" | tail -40
} > .tdd/red/$h.txt
print -r -- "red: $test fails (exit $code); proof saved in .tdd/red/$h.txt. Check the failure is the bug:"
print -r -- "$out" | tail -15

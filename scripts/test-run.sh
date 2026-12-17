#!/bin/zsh
test=$1
case $test in
  scripts/tests/*.test.sh) exec zsh $test ;;
  Tests/BackroomCoreTests/*.swift) ;;
  *) print -r -- "test-run: $test is neither scripts/tests/<name>.test.sh nor Tests/BackroomCoreTests/<Name>.swift"; exit 2 ;;
esac
[[ -f $test ]] || { print -r -- "test-run: $test does not exist"; exit 2 }
command -v swift >/dev/null 2>&1 || { print -r -- "test-run: $test needs swift"; exit 2 }
suite=${${test:t}%.swift}
tmpdir=$(mktemp -d) || exit 2
trap 'rm -rf "$tmpdir"' EXIT
if ! built=$(swift build --build-tests --scratch-path $tmpdir 2>&1); then
  print -r -- "$built" | grep -E 'error:' | sort -u | head -20
  print -r -- "test-run: $test does not build. A red proof must fail by its checks against the unfixed code, so the test must compile there."
  exit 2
fi
out=$(swift test --skip-build --scratch-path $tmpdir --filter "BackroomCoreTests\\.$suite/" 2>&1); code=$?
print -r -- "$out" | grep -vE '^(\[[0-9]+/[0-9]+\]|Building for|Compiling|Write |Emitting)' | tail -60
ran=$(print -r -- "$out" | sed -n 's/.*Test run with \([0-9][0-9]*\) tests\{0,1\} .*/\1/p' | tail -1)
if [[ -z $ran && $code -ne 0 ]]; then
  print -r -- "test-run: $test stopped before its checks reported (a crash): a red proof must fail by a named check"
  exit 2
fi
if [[ ${ran:-0} -eq 0 ]]; then
  print -r -- "test-run: no test ran from $test: put its tests in struct $suite"
  exit 2
fi
exit $code

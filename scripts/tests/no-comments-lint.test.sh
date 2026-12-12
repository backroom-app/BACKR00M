#!/bin/zsh
cd "${0:A:h}/../.."
command -v swiftlint >/dev/null 2>&1 || exec scripts/skip-step.sh "no-comments-lint test: no swiftlint, skipped"
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
fail=0
lint() { mkdir -p ${1:h}; print -r -- "$2" > $1; swiftlint lint --quiet --no-cache --config .swiftlint.yml --only-rule no_comments_in_cleaned_files $1 2>&1 | grep -c '(no_comments_in_cleaned_files)' }
for place in $tmpdir/Tests/BackroomCoreTests/ProbeTests.swift $tmpdir/Tests/Other/ProbeHelper.swift $tmpdir/Backroom/Backend/Support/Probe.swift $tmpdir/Backroom/Core/History/Probe.swift $tmpdir/Backroom/Core/Library/Probe.swift; do
  [[ $(lint $place 'let a = 1 // why') -ge 1 ]] || { print -r -- "FAIL: a line comment in ${place#$tmpdir/} passed"; fail=1 }
  [[ $(lint $place '/* why */
let a = 1') -ge 1 ]] || { print -r -- "FAIL: a block comment in ${place#$tmpdir/} passed"; fail=1 }
  [[ $(lint $place 'let a = "https://example.com/*"') -eq 0 ]] || { print -r -- "FAIL: a // or /* inside a string in ${place#$tmpdir/} was flagged"; fail=1 }
done
[[ $fail -eq 0 ]] && print "no-comments-lint: ok"
exit $fail

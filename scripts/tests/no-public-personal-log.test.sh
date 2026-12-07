#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
dir=scripts/tests/no-public-personal-log
lint() { swiftlint lint --quiet --no-cache --config .swiftlint.yml --only-rule no_public_personal_log "$@" 2>&1 | grep -c '(no_public_personal_log)' }
fail=0
backend=$tmpdir/app/Backend
debug=$tmpdir/AppleMusicReplica/Debug
mkdir -p $backend $debug
cp $dir/bad/*.swift $dir/good/*.swift $backend/
cp $dir/bad/PublicTitle.swift $debug/
for f in $dir/bad/*.swift; do
  [[ $(lint $backend/${f:t}) -ge 1 ]] || { print -r -- "the lint rule missed ${f:t}"; fail=1 }
done
n=$(lint $backend/PrivateValues.swift)
[[ $n -eq 0 ]] || { print -r -- "private values and public ids were flagged ($n)"; fail=1 }
[[ $(lint $debug/PublicTitle.swift) -eq 0 ]] || { print -r -- "a Debug-only file was flagged"; fail=1 }
out=$(swiftlint lint --quiet --strict --only-rule no_public_personal_log --baseline .swiftlint-baseline.json 2>&1) || {
  print -r -- "the app logs personal data in public:"; print -r -- "$out"; fail=1
}
exit $fail

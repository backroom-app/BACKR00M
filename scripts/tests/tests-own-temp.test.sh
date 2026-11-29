#!/bin/sh
cd "$(dirname "$0")/../.." || exit 1
t=$(mktemp -d)
trap 'rm -rf "$t"' EXIT
printf '%s\n' 'out=${TMPDIR:-/tmp}/thing-test' > "$t/bad.test.sh"
scripts/tests-own-temp.sh "$t" >/dev/null && { echo "tests-own-temp missed a fixed temp path"; exit 1; }
printf '%s\n' 'tmpdir=$(mktemp -d)' 'out=$tmpdir/thing-test' > "$t/bad.test.sh"
scripts/tests-own-temp.sh "$t" >/dev/null || { echo "tests-own-temp flagged a per-run temp folder"; exit 1; }
exit 0

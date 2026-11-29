#!/bin/sh
cd "${AMR_GUARD_ROOT:-$(dirname "$0")/..}" || exit 1
dir=${1:-scripts/tests}
hits=$(grep -rnE '(\$\{TMPDIR[^}]*\}|\$TMPDIR|/tmp)/[A-Za-z0-9._-]+' "$dir" --include='*.test.sh' 2>/dev/null | grep -v 'tests-own-temp')
[ -z "$hits" ] && exit 0
echo "Tests build in their own temp folder (tmpdir=\$(mktemp -d)), never a fixed temp path that two gate runs share:"
echo "$hits"
exit 1

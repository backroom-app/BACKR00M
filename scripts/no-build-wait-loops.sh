#!/bin/sh
cd "${AMR_GUARD_ROOT:-$(dirname "$0")/..}" || exit 1
dir=${1:-.}
hits=$(grep -rnE 'while +pgrep[^;]*(sign-install|xcodebuild|unit-tests)' "$dir" --include='*.sh' --include='*.md' --include='*.py' 2>/dev/null | grep -v 'scripts/no-build-wait-loops.sh' | grep -v 'scripts/tests/no-build-wait-loops')
[ -z "$hits" ] && exit 0
echo "Phone builds and tests queue on their own lock (/tmp/amr-phone.lockfile in sign-install.sh / unit-tests.sh); a 'while pgrep' wait matches other waiting shells and deadlocks:"
echo "$hits"
exit 1

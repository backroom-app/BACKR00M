#!/bin/sh
cd "${AMR_GUARD_ROOT:-$(dirname "$0")/..}" || exit 1
dir=${1:-AppleMusicReplica/Views/MCUI}
hits=$(grep -rnE '\bf_0x[0-9a-f]+\b' "$dir" --include='*.swift' 2>/dev/null)
[ -z "$hits" ] && exit 0
echo "Now Playing port fields use Apple's real names (from the field records), not f_0x placeholders:"
echo "$hits"
exit 1

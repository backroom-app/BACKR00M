#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
out=$tmpdir/saved-match-test
swiftc -swift-version 6 -o "$out" \
  AppleMusicReplica/Backend/Search/SavedMatches.swift AppleMusicReplica/Backend/Support/Cancellation.swift \
  AppleMusicReplica/Backend/Store/Store.swift AppleMusicReplica/Backend/Support/Hex.swift AppleMusicReplica/Backend/Store/StoreDisk.swift AppleMusicReplica/Backend/Store/Locked.swift AppleMusicReplica/Backend/Store/LRUCache.swift \
  AppleMusicReplica/Backend/Support/Work.swift AppleMusicReplica/Backend/Support/WorkActivity.swift \
  scripts/tests/saved-match/main.swift 2>&1 || exit 1
fail=0
"$out" "$tmpdir/cache" || fail=1
grep -q 'matches\.play(' AppleMusicReplica/Backend/Search/PlaybackResolver.swift || { echo "FAIL full songs play through the saved matches"; fail=1 }
grep -q 'matches\.doubt(' AppleMusicReplica/Backend/Search/PlaybackResolver.swift || { echo "FAIL a song whose audio died is checked next time"; fail=1 }
grep -q 'streamGaveUp?(track)' AppleMusicReplica/Backend/Playback/PlaybackCoordinator.swift || { echo "FAIL the player reports audio that died"; fail=1 }
grep -q 'streamGaveUp = ' AppleMusicReplica/Backend/Playback/MusicBackend.swift || { echo "FAIL the report reaches the saved matches"; fail=1 }
exit $fail

#!/bin/zsh
cd "${0:A:h}/../.."
. scripts/tests/lib/needs-swiftc.sh
app=Backroom
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
out=$tmpdir/saved-match-test
swiftc -swift-version 6 -o "$out" \
  Backroom/Backend/Search/SavedMatches.swift Backroom/Core/Shared/Cancellation.swift \
  Backroom/Backend/Store/Cache.swift Backroom/Core/Shared/StoreLookup.swift Backroom/Core/Shared/Hex.swift Backroom/Core/Shared/Hashing.swift Backroom/Backend/Store/StoreDisk.swift Backroom/Backend/Work/Locked.swift Backroom/Core/Shared/LRUCache.swift \
  Backroom/Backend/Work/Work.swift Backroom/Core/Work/Newest.swift Backroom/Backend/Support/WorkActivity.swift Backroom/Core/Support/ActivityItem.swift \
  scripts/tests/saved-match/main.swift 2>&1 || exit 1
fail=0
"$out" "$tmpdir/cache" || fail=1
grep -q 'matches\.play(' Backroom/Backend/Search/PlaybackResolver.swift || { echo "FAIL full songs play through the saved matches"; fail=1 }
grep -q 'matches\.doubt(' Backroom/Backend/Search/PlaybackResolver.swift || { echo "FAIL a song whose audio died is checked next time"; fail=1 }
cat $app/Backend/Playback/PlaybackCoordinator*.swift > $tmpdir/PlaybackCoordinator-all.swift
grep -q 'streamGaveUp?(track)' $tmpdir/PlaybackCoordinator-all.swift || { echo "FAIL the player reports audio that died"; fail=1 }
grep -q 'streamGaveUp = ' Backroom/Backend/Playback/MusicBackend.swift || { echo "FAIL the report reaches the saved matches"; fail=1 }
exit $fail

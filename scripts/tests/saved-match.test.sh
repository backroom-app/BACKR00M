#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
out=$tmpdir/saved-match-test
swiftc -swift-version 6 -o "$out" \
  Backroom/Backend/Search/SavedMatches.swift Backroom/Core/Shared/Cancellation.swift \
  Backroom/Backend/Store/Store.swift Backroom/Core/Shared/StoreLookup.swift Backroom/Core/Shared/Hex.swift Backroom/Core/Shared/Hashing.swift Backroom/Backend/Store/StoreDisk.swift Backroom/Backend/Store/Locked.swift Backroom/Backend/Store/LRUCache.swift \
  Backroom/Backend/Support/Work.swift Backroom/Core/Work/Newest.swift Backroom/Backend/Support/WorkActivity.swift \
  scripts/tests/saved-match/main.swift 2>&1 || exit 1
fail=0
"$out" "$tmpdir/cache" || fail=1
grep -q 'matches\.play(' Backroom/Backend/Search/PlaybackResolver.swift || { echo "FAIL full songs play through the saved matches"; fail=1 }
grep -q 'matches\.doubt(' Backroom/Backend/Search/PlaybackResolver.swift || { echo "FAIL a song whose audio died is checked next time"; fail=1 }
grep -q 'streamGaveUp?(track)' Backroom/Backend/Playback/PlaybackCoordinator.swift || { echo "FAIL the player reports audio that died"; fail=1 }
grep -q 'streamGaveUp = ' Backroom/Backend/Playback/MusicBackend.swift || { echo "FAIL the report reaches the saved matches"; fail=1 }
exit $fail

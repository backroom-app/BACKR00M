#!/bin/zsh
cd "${0:A:h}/../.."
. scripts/tests/lib/needs-swiftc.sh
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
out=$tmpdir/lyric-retry-test
swiftc -swift-version 6 -o "$out" \
  Backroom/Core/Models/MusicModels.swift Backroom/Core/Lyrics/LyricMatch.swift Backroom/Backend/Lyrics/LyricLookup.swift \
  Backroom/Backend/Store/Cache.swift Backroom/Core/Shared/StoreLookup.swift Backroom/Core/Shared/Hex.swift Backroom/Core/Shared/Hashing.swift Backroom/Backend/Store/StoreDisk.swift Backroom/Backend/Work/Locked.swift Backroom/Core/Shared/LRUCache.swift \
  Backroom/Backend/Work/Work.swift Backroom/Core/Work/Newest.swift Backroom/Backend/Support/WorkActivity.swift Backroom/Core/Support/ActivityItem.swift Backroom/Core/Shared/Cancellation.swift \
  scripts/tests/lyric-retry/main.swift 2>&1 || exit 1
fail=0
"$out" "$tmpdir/cache" || fail=1
grep -q 'LyricLookup\.outcome(' Backroom/Backend/Lyrics/LyricsService.swift || { echo "FAIL the app looks lyrics up through the shared lookup"; fail=1 }
grep -q 'LyricLookup\.rows(' Backroom/Backend/Modules/ModuleRegistry.swift || { echo "FAIL a failed lyrics add-on call reaches the app"; fail=1 }
grep -q "Couldn't load lyrics" Backroom/Views/Lyrics/LyricsPane.swift || { echo "FAIL the lyrics screen says could not load"; fail=1 }
exit $fail

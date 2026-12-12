#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
out=$tmpdir/lyric-late-test
swiftc -swift-version 6 -o "$out" \
  Backroom/Core/Models/MusicModels.swift Backroom/Core/Lyrics/LyricMatch.swift Backroom/Backend/Lyrics/LyricLookup.swift \
  Backroom/Backend/Store/Cache.swift Backroom/Core/Shared/StoreLookup.swift Backroom/Core/Shared/Hex.swift Backroom/Core/Shared/Hashing.swift Backroom/Backend/Store/StoreDisk.swift Backroom/Backend/Store/Locked.swift Backroom/Backend/Store/LRUCache.swift \
  Backroom/Backend/Support/Work.swift Backroom/Backend/Support/WorkActivity.swift Backroom/Core/Shared/Cancellation.swift \
  scripts/tests/lyric-late/main.swift 2>&1 || exit 1
fail=0
"$out" || fail=1
grep -q 'turns\.next()' Backroom/Views/Lyrics/LyricsPane.swift || { echo "FAIL a song change starts a new turn"; fail=1 }
grep -q 'turns\.ask { await LyricsService\.candidates(for: track) }' Backroom/Views/Lyrics/LyricsPane.swift || { echo "FAIL the refresh button drops a late answer"; fail=1 }
grep -q 'turns\.ask { await LyricsService\.outcome(for: track) }' Backroom/Views/Lyrics/LyricsPane.swift || { echo "FAIL unpinning drops a late answer"; fail=1 }
exit $fail

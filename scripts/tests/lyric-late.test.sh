#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
out=$tmpdir/lyric-late-test
swiftc -swift-version 6 -o "$out" \
  AppleMusicReplica/Backend/Models/MusicModels.swift AppleMusicReplica/Backend/Lyrics/LyricMatch.swift AppleMusicReplica/Backend/Lyrics/LyricLookup.swift \
  AppleMusicReplica/Backend/Store/Store.swift AppleMusicReplica/Backend/Support/Hex.swift AppleMusicReplica/Backend/Store/StoreDisk.swift AppleMusicReplica/Backend/Store/Locked.swift AppleMusicReplica/Backend/Store/LRUCache.swift \
  AppleMusicReplica/Backend/Support/Work.swift AppleMusicReplica/Backend/Support/WorkActivity.swift AppleMusicReplica/Backend/Support/Cancellation.swift \
  scripts/tests/lyric-late/main.swift 2>&1 || exit 1
fail=0
"$out" || fail=1
grep -q 'turns\.next()' AppleMusicReplica/Views/Lyrics/LyricsPane.swift || { echo "FAIL a song change starts a new turn"; fail=1 }
grep -q 'turns\.ask { await LyricsService\.candidates(for: track) }' AppleMusicReplica/Views/Lyrics/LyricsPane.swift || { echo "FAIL the refresh button drops a late answer"; fail=1 }
grep -q 'turns\.ask { await LyricsService\.outcome(for: track) }' AppleMusicReplica/Views/Lyrics/LyricsPane.swift || { echo "FAIL unpinning drops a late answer"; fail=1 }
exit $fail

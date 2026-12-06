#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
out=$tmpdir/lyric-retry-test
swiftc -swift-version 6 -o "$out" \
  AppleMusicReplica/Backend/Models/MusicModels.swift AppleMusicReplica/Backend/Lyrics/LyricMatch.swift AppleMusicReplica/Backend/Lyrics/LyricLookup.swift \
  AppleMusicReplica/Backend/Store/Store.swift AppleMusicReplica/Backend/Support/Hex.swift AppleMusicReplica/Backend/Store/StoreDisk.swift AppleMusicReplica/Backend/Store/Locked.swift AppleMusicReplica/Backend/Store/LRUCache.swift \
  AppleMusicReplica/Backend/Support/Work.swift AppleMusicReplica/Backend/Support/WorkActivity.swift AppleMusicReplica/Backend/Support/Cancellation.swift \
  scripts/tests/lyric-retry/main.swift 2>&1 || exit 1
fail=0
"$out" "$tmpdir/cache" || fail=1
grep -q 'LyricLookup\.outcome(' AppleMusicReplica/Backend/Lyrics/LyricsService.swift || { echo "FAIL the app looks lyrics up through the shared lookup"; fail=1 }
grep -q 'LyricLookup\.rows(' AppleMusicReplica/Backend/Modules/ModuleRegistry.swift || { echo "FAIL a failed lyrics add-on call reaches the app"; fail=1 }
grep -q "Couldn't load lyrics" AppleMusicReplica/Views/Lyrics/LyricsPane.swift || { echo "FAIL the lyrics screen says could not load"; fail=1 }
exit $fail

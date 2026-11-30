#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
out=$tmpdir/lyric-retry-test
src=AppleMusicReplica/Backend
swiftc -swift-version 6 -o "$out" \
  $src/Models/MusicModels.swift $src/Lyrics/LyricMatch.swift $src/Lyrics/LyricLookup.swift \
  $src/Store/Store.swift $src/Store/StoreDisk.swift $src/Store/Locked.swift $src/LRUCache.swift \
  $src/Support/Work.swift $src/Support/WorkActivity.swift $src/Support/Cancellation.swift \
  scripts/tests/lyric-retry/main.swift 2>&1 || exit 1
fail=0
"$out" "$tmpdir/cache" || fail=1
service=$src/Lyrics/LyricsService.swift
grep -q 'LyricLookup\.outcome(' $service || { echo "FAIL the app looks lyrics up through the shared lookup"; fail=1 }
grep -q 'LyricLookup\.rows(' $src/Modules/ModuleRegistry.swift || { echo "FAIL a failed lyrics add-on call reaches the app"; fail=1 }
grep -q "Couldn't load lyrics" AppleMusicReplica/Views/LyricsPane.swift || { echo "FAIL the lyrics screen says could not load"; fail=1 }
exit $fail

#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
out=$tmpdir/lyric-pick-test
swiftc -o "$out" AppleMusicReplica/Backend/Models/MusicModels.swift AppleMusicReplica/Backend/Lyrics/LyricMatch.swift scripts/tests/lyric-pick/main.swift 2>&1 || exit 1
fail=0
"$out" || fail=1
grep -q 'lyrics.offered = raw\["offered"\] as? Bool' AppleMusicReplica/Backend/Lyrics/LyricsService.swift || { echo "FAIL the app keeps the add-on's thrown-out mark"; fail=1 }
grep -q '\.automaticSynced' AppleMusicReplica/Backend/Lyrics/LyricsService.swift || { echo "FAIL the synced pick the app makes by itself skips thrown-out sheets"; fail=1 }
exit $fail

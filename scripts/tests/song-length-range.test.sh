#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
out=$tmpdir/song-length-range-test
swiftc -swift-version 6 -o "$out" Backroom/Views/Shared/SongLength.swift scripts/tests/song-length-range/main.swift 2>&1 || exit 1
fail=0
SWIFT_BACKTRACE=enable=no "$out" 2>&1 || { echo "FAIL a song length out of range crashes or shows wrong"; fail=1 }
grep -q 'duration: SongLength.usable(duration)' Backroom/Backend/Library/LibraryScanner.swift || { echo "FAIL a file's length is range-checked when it is read"; fail=1 }
[[ $(grep -c 'durationSeconds: SongLength.whole(track.duration)' Backroom/Views/Album/AlbumPresentation.swift) -eq 2 ]] || { echo "FAIL album and playlist rows take whole seconds from SongLength.whole"; fail=1 }
grep -q 'compactMap(SongLength.usable)' Backroom/Views/Album/AlbumPresentation.swift || { echo "FAIL the album minutes line skips lengths out of range"; fail=1 }
grep -q 'SongLength.whole(TimeInterval($1.durationSeconds))' Backroom/Backend/Models/Models.swift || { echo "FAIL the album footer adds lengths that cannot overflow"; fail=1 }
grep -q 'SongLength.usable(item.duration)' Backroom/Backend/LastFM/LastFMClient.swift || { echo "FAIL Last.fm gets a length only when it is in range"; fail=1 }
exit $fail

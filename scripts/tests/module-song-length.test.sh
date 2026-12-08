#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
app=$PWD/AppleMusicReplica
fail=0
out=$tmpdir/module-song-length-test
if swiftc -swift-version 6 -o "$out" AppleMusicReplica/Views/Shared/SongLength.swift scripts/tests/module-song-length/main.swift >$tmpdir/build.log 2>&1; then
  SWIFT_BACKTRACE=enable=no "$out" 2>&1 || { echo "FAIL a module's song length out of range is kept"; fail=1 }
else
  echo "FAIL the module song length test does not build:"; grep -m3 'error:' $tmpdir/build.log; fail=1
fi
awk '/func decodeTrack\(/,/^    }$/' $app/Backend/Modules/ModuleEngine.swift | grep -q 'SongLength\.reported(seconds: dict\["duration"\], milliseconds: dict\["durationMs"\])' \
  || { echo "FAIL a module's song length is kept only when it is in range"; fail=1 }
hits=$(grep -rnE 'Int\(\(?[A-Za-z_.]+\.duration \?\? 0' $app --include='*.swift' | grep -v '/Views/MCUI/\|/Views/Settings/Chroma/')
[[ -z $hits ]] || { echo "FAIL a saved song length is turned into a whole number without SongLength:"; print -r -- "$hits"; fail=1 }
grep -q 'durationSeconds: SongLength.whole(track.duration)' $app/Views/Library/FavoritesView.swift || { echo "FAIL Favorites rows take whole seconds from SongLength.whole"; fail=1 }
grep -q 'compactMap(SongLength.usable)' $app/Views/Library/FavoritesView.swift || { echo "FAIL the Favorites minutes line skips lengths out of range"; fail=1 }
[[ $(grep -c 'SongLength.whole(item.duration)\|SongLength.whole(match.duration)' $app/Backend/Search/PlaybackResolver.swift) -eq 2 ]] || { echo "FAIL the version audio log line writes lengths through SongLength.whole"; fail=1 }
grep -q 'min(max(SongLength.usable(duration) ?? 0, 1), maxSeconds)' $app/Backend/Artwork/LyricVideoRenderer.swift || { echo "FAIL the lyric video length is range-checked before frames are counted"; fail=1 }
grep -q 'min(max(SongLength.usable(length) ?? 0, 1), 30)' $app/Backend/Artwork/LyricClipRenderer.swift || { echo "FAIL the lyric clip length is range-checked before frames are counted"; fail=1 }
exit $fail

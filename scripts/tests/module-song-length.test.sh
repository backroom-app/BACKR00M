#!/bin/zsh
cd "${0:A:h}/../.."
app=$PWD/Backroom
fail=0
awk '/func decodeTrack\(/,/^    }$/' $app/Backend/Modules/ModuleEngine.swift | grep -q 'SongLength\.reported(seconds: dict\["duration"\], milliseconds: dict\["durationMs"\])' \
  || { echo "FAIL a module's song length is kept only when it is in range"; fail=1 }
hits=$(grep -rnE 'Int\(\(?[A-Za-z_.]+\.duration \?\? 0' $app --include='*.swift' | grep -v '/Views/MCUI/\|/Views/Settings/Chroma/')
[[ -z $hits ]] || { echo "FAIL a saved song length is turned into a whole number without SongLength:"; print -r -- "$hits"; fail=1 }
grep -q 'SongListPage(' $app/Views/Library/FavoritesView.swift && grep -q 'AlbumPresentation.makePlaylistAlbum(' $app/Views/Library/SongListPage.swift || { echo "FAIL Favorites builds its rows through SongListPage and makePlaylistAlbum"; fail=1 }
playlist=$(awk '/static func makePlaylistAlbum\(/,/^    }$/' $app/Views/Album/AlbumPresentation.swift)
print -r -- "$playlist" | grep -q 'durationSeconds: SongLength.whole(track.duration)' || { echo "FAIL Favorites rows take whole seconds from SongLength.whole"; fail=1 }
print -r -- "$playlist" | grep -q 'metadata(songCount:' && awk '/static func metadata\(songCount:/,/^    }$/' $app/Views/Album/AlbumPresentation.swift | grep -q 'compactMap(SongLength.usable)' || { echo "FAIL the Favorites minutes line skips lengths out of range"; fail=1 }
[[ $(grep -c 'SongLength.whole(item.duration)\|SongLength.whole(match.duration)' $app/Backend/Search/PlaybackResolver.swift) -eq 2 ]] || { echo "FAIL the version audio log line writes lengths through SongLength.whole"; fail=1 }
grep -q 'min(max(SongLength.usable(duration) ?? 0, 1), maxSeconds)' $app/Backend/Artwork/LyricVideoRenderer.swift || { echo "FAIL the lyric video length is range-checked before frames are counted"; fail=1 }
grep -q 'min(max(SongLength.usable(length) ?? 0, 1), 30)' $app/Backend/Artwork/LyricClipRenderer.swift || { echo "FAIL the lyric clip length is range-checked before frames are counted"; fail=1 }
exit $fail

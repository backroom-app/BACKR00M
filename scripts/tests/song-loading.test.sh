#!/bin/zsh
cd "${0:A:h}/../.."
. scripts/tests/lib/needs-swiftc.sh
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
app=$PWD/Backroom
fail=0
out=$tmpdir/song-loading-test
if ! swiftc -swift-version 6 -o "$out" $app/Core/Models/MusicModels.swift $app/Core/Playback/PlaybackRules.swift $app/Backend/Playback/PlaybackRules+RepeatMode.swift scripts/tests/song-loading/main.swift >$tmpdir/build.log 2>&1; then
  print -r -- "FAIL the song loading test does not build:"; grep -m3 'error:' $tmpdir/build.log; fail=1
else
  SWIFT_BACKTRACE=enable=no "$out" || fail=1
fi
rings=$(grep -rln 'LoadingRingView(' $app --include='*.swift' | sed "s|^$app/||" | grep -v -e '^Views/Shared/LoadingRingView.swift$' -e '^Views/Album/AlbumSongRow.swift$')
[[ -n $rings ]] && { print -r -- "FAIL the loading ring is drawn outside the shared songLoading piece (Views/Shared/LoadingRingView.swift):"; print -r -- "$rings"; fail=1 }
writers=$(grep -rn 'SongLoading.shared.set(' $app --include='*.swift' | grep -v '/Backend/Playback/PlaybackCoordinator[^/]*\.swift:')
[[ -n $writers ]] && { print -r -- "FAIL only PlaybackCoordinator says which song is loading:"; print -r -- "$writers"; fail=1 }
cat $app/Backend/Playback/PlaybackCoordinator*.swift > $tmpdir/PlaybackCoordinator-all.swift
grep -qF 'SongLoading.shared.set(savedOnPhone(track) ? nil : LoadingSong(' $tmpdir/PlaybackCoordinator-all.swift || { print -r -- "FAIL a tapped song that is not on the phone does not mark itself as loading"; fail=1 }
grep -qF 'player.lookUp(title:' $app/Backend/Playback/StartPlayback.swift || { print -r -- "FAIL a looked-up song (Social) shows no loading while it is found"; fail=1 }
typeset -A rows
rows=(
  Views/Album/AlbumSongRow.swift "album, playlist and Favorites rows"
  Views/Library/LibraryHome.swift "Library song rows"
  Views/Search/SearchView+Rows.swift "Search song rows"
  Views/Artist/OnlineArtistView+TopSongs.swift "artist Top Songs"
  Views/Artist/AppleSeeAllViews.swift "Top Songs See All"
  Views/Stats/RadioView.swift "Stats song rows"
  Views/Social/SocialSample.swift "Social covers (notes, charts, profiles, Inbox, Messages)"
  Views/Social/SongShareSheet.swift "songs sent in Messages"
  Views/Trackers/ArtistCatalogView.swift "Trackers catalog rows"
)
for file in ${(k)rows}; do
  grep -qE '\.songLoading(InPlace)?\(|loading\.shows\(' $app/$file || { print -r -- "FAIL ${rows[$file]} do not show the loading ring on the tapped song ($file)"; fail=1 }
done
grep -qE '\.songLoading\(loadingID\)' $app/Views/Shared/StatsLook.swift || { print -r -- "FAIL grid tiles (ArtworkGridTile) cannot show the loading ring on a tapped song"; fail=1 }
awk '/func songsGrid\(/,/^    }$/' $app/Views/Stats/RadioView.swift | grep -q 'loadingID: row.track.id' || { print -r -- "FAIL the Stats songs grid does not show the loading ring on the tapped song (RadioView songsGrid)"; fail=1 }
grep -qF '.songLoadingInPlace(TrackerSongs.rowID(row, artist: artist), shows: tappedRowID == row.id)' $app/Views/Trackers/ArtistCatalogView.swift || { print -r -- "FAIL Trackers catalog rows do not swap the track number for the loading ring on the tapped song"; fail=1 }
grep -qF 'TrackerSongs.rowID(row, artist: artist)' $app/Views/Trackers/TrackerSongs.swift || { print -r -- "FAIL the Trackers row ring and the played song do not share one id (TrackerSongs.rowID)"; fail=1 }
grep -qF 'LoadingSong.barShows(song, rowsShowing: rowsShowing)' $app/Backend/Playback/StartPlayback.swift || { print -r -- "FAIL the music bar ring does not hear how many rows show the loading song, so two rings show for one song (SongLoading.shows(.anySong))"; fail=1 }
for file in Views/Shared/LoadingRingView.swift Views/Album/AlbumSongRow.swift; do
  grep -qF '.countsAsLoadingRing(' $app/$file || { print -r -- "FAIL a row's loading ring is not counted, so the music bar draws a second ring for the same song ($file)"; fail=1 }
done
[[ $fail -eq 0 ]] && print "song loading wiring: ok"
exit $fail

#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
app=$PWD/Backroom
fail=0
pc=$tmpdir/PlaybackCoordinator-all.swift
cat $app/Backend/Playback/PlaybackCoordinator*.swift > $tmpdir/PlaybackCoordinator-all.swift
wire=$(awk '/func wireRemoteCommandsIfNeeded\(\)/,/^    }$/' $pc)
if ! print -r -- "$wire" | grep -q 'center.likeCommand.localizedTitle = "Favorite"' || ! print -r -- "$wire" | grep -q 'center.likeCommand.addTarget'; then
  print -r -- "FAIL the lock screen has a Favorite button (MPRemoteCommandCenter likeCommand, titled Favorite) (owner, Dec 14)"
  fail=1
fi
if ! print -r -- "$wire" | grep -q 'LibraryState.shared.apply(.favoriteToggled(track))'; then
  print -r -- "FAIL the lock screen's Favorite toggles through the app's own favorite toggle, LibraryState.apply(.favoriteToggled)"
  fail=1
fi
sync=$(awk '/private func syncFavoriteCommand\(\)/,/^    }$/' $pc)
if ! print -r -- "$sync" | grep -q 'likeCommand.isActive = currentTrack.map { LibraryState.shared.isFavorite($0.id) } ?? false'; then
  print -r -- "FAIL the lock screen's Favorite shows whether the playing song is a favorite (likeCommand.isActive from LibraryState.isFavorite)"
  fail=1
fi
if ! grep -q 'withObservationTracking { _ = LibraryState.shared.favorites }' $pc || ! awk '/func updateNowPlayingInfo\(/,/^    }$/' $pc | grep -q 'syncFavoriteCommand()'; then
  print -r -- "FAIL the Favorite state follows a star tapped in the app and the song changing (it watches LibraryState.favorites and syncs on every Now Playing push)"
  fail=1
fi
exit $fail

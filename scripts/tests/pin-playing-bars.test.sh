#!/bin/zsh
cd "${0:A:h}/../.."
fail=0
app=AppleMusicReplica
home=$app/Views/Library/LibraryHome.swift
tiles=$app/Views/Shared/StatsLook.swift
grep -q 'EqualizerBars(playing: nowPlaying)' $tiles || { echo "FAIL tiles do not draw EqualizerBars before the name"; fail=1 }
grep -q 'struct EqualizerBars' $app/Views/Album/AlbumSongRow.swift || { echo "FAIL EqualizerBars is not the album view's"; fail=1 }
grep -q 'nowPlaying: nowPlaying' $home || { echo "FAIL pinned tiles are not given the playing state"; fail=1 }
grep -q 'StartPlayback.album(songs, shuffled: false)' $home || { echo "FAIL a first tap on a pin does not play it"; fail=1 }
grep -q 'guard nowPlaying == nil else' $home || { echo "FAIL a tap on the playing pin does not open it"; fail=1 }
exit $fail

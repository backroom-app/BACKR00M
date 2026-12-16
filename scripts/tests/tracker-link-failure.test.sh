#!/bin/zsh
cd "${0:A:h}/../.."
fail=0
app=$PWD/Backroom
catalog=$app/Views/Trackers/ArtistCatalogView.swift
songs=$app/Views/Trackers/TrackerSongs.swift
for f in $catalog $songs; do
  if grep -q 'TrackLinkResolver\.resolve(track:' $f; then
    print -r -- "FAIL $f asks TrackLinkResolver.resolve(track:), whose nil is both \"no link\" and \"the lookup failed\"; it must read TrackLinkResolver.answer(track:) so only a real no-link answer marks a song dead"
    fail=1
  fi
  if ! grep -qE 'case \.none' $f; then
    print -r -- "FAIL $f does not mark a song dead only on a .none link answer"
    fail=1
  fi
done
if grep -qE 'if let url \{ resolved\[id\] = url \} else \{ failed\.insert\(id\) \}' $songs; then
  print -r -- "FAIL TrackerSongs.playable saves every song whose lookup gave no URL as dead forever, timeouts and errors included"
  fail=1
fi
(( fail )) || print -r -- "ok: a failed link lookup is not saved as a dead song"
exit $fail

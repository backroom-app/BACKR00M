#!/bin/zsh
cd "${0:A:h}/../.."
fail=0
app=Backroom
settings=$app/Views/Settings/BackendSettingsView.swift
for word in 'Library grid' 'Waveform playback bar' 'colorful context menus'; do
  grep -q "$word" $settings && { print "Settings no longer offers \"$word\" (owner, Dec 12)"; fail=1 }
done
grep -rqE 'plainContextMenus|AMRModPlainContextMenus|amrPlainMenusOn' Backroom && { print "Menus are always plain white: no plainContextMenus switch left (owner, Dec 12)"; fail=1 }
grep -q 'usesWaveform' Backroom/Views/NowPlaying/NowPlayingProgressBars.swift && { print "Now Playing always shows the waveform (owner, Dec 12): no waveform switch left, not even one fixed on"; fail=1 }
grep -qE 'waveformScrubber|libraryGridColumns|AMRModWaveformScrubber|AMRModLibraryGridColumns' Backroom/Backend/Settings/ModSettings.swift && { print "The removed Library grid and waveform switches are not stored, loaded or published (review K3)"; fail=1 }
[[ -e Backroom/Views/Settings/Chroma/LibraryPreviewCard.swift ]] && { print "The Library grid preview card went with its switch (review K3)"; fail=1 }
grep -q 'private var gridColumnCount: Int { 3 }' Backroom/Views/Library/LibraryListsView.swift || { print "The Library grid is always 3 across (owner, Dec 12)"; fail=1 }
exit $fail

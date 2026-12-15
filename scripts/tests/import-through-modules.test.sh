#!/bin/zsh
cd "${0:A:h}/../.."
app=$PWD/Backroom
fail=0
importer=$app/Backend/Import/LibraryImporter.swift
page=$app/Views/Settings/ImportLibraryView.swift
turn=$app/Core/Import/ImportModuleTurn.swift
[[ -f $turn ]] || { print -r -- "FAIL there is no ImportModuleTurn in Core/Import: which module an imported song is matched through (the user's module order, top first, the next only when one has no match) is decided in Core"; fail=1 }
grep -qF 'ITunesProvider' $importer && { print -r -- "FAIL LibraryImporter still asks Apple's catalog (owner, Dec 15: \"It's not even supposed to be using Apple catalog. Audio files are from whatever module is at the top of the user list.\")"; fail=1 }
grep -qF 'ModuleRegistry.shared.searchSources' $importer || { print -r -- "FAIL LibraryImporter does not take the user's streaming modules in their saved order (ModuleRegistry.searchSources, as playback and Search do)"; fail=1 }
grep -qF 'ModuleRegistry.shared.search(query:' $importer || { print -r -- "FAIL LibraryImporter does not search through the module registry"; fail=1 }
grep -qF 'ImportModuleTurn(' $importer || { print -r -- "FAIL LibraryImporter does not pick the module to ask through ImportModuleTurn"; fail=1 }
for file in $importer $page $app/Core/Import/ImportPace.swift; do
  grep -nE "Apple's catalog|Waiting for Apple" $file && { print -r -- "FAIL ${file:t} still tells the user about Apple's catalog: the import goes through their modules"; fail=1 }
done
grep -qF 'CatalogMerge.matchKey(title: $0.title, artist: $0.artistName) == key' $importer || { print -r -- "FAIL songs already on the phone are no longer matched to the phone's copy first"; fail=1 }
grep -qF 'MPMediaQuery.playlists()' $importer || { print -r -- "FAIL the Music app import (songs already on the phone) changed"; fail=1 }
exit $fail

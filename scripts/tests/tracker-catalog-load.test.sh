#!/bin/zsh
cd "${0:A:h}/../.."
app=$PWD/Backroom
catalog=$app/Views/Trackers/ArtistCatalogView.swift
home=$app/Views/Trackers/HomeExploreView.swift
fail=0
grep -qF '.songLoadingInPlace(TrackerSongs.rowID(row, artist: artist), shows: tappedRowID == row.id)' $catalog || { print -r -- "FAIL every catalog row sharing the tapped song's link (Kanye's tracker lists 629 songs twice) shows the loading ring: only the tapped row may (owner, Dec 16: \"I see 2 loading rings still\")"; fail=1 }
awk '/private func play\(_ row: CatalogRow\)/,/^    }$/' $catalog | grep -qF 'tappedRowID = row.id' || { print -r -- "FAIL play(_:) does not remember which row was tapped, so the ring cannot pick it"; fail=1 }
for f in $catalog $home; do
  load=$(awk '/private func load\(\) async \{/,/^    }$/' $f)
  print -r -- "$load" | grep -qE 'isCancellation \{ loading = false; return \}' && { print -r -- "FAIL ${f:t}: a cancelled load ends loading with nothing to show and no message, so the page stays blank (owner, Dec 16: \"Artist catalog don't list\")"; fail=1 }
  print -r -- "$load" | grep -qF 'if error.isCancellation, Task.isCancelled' || { print -r -- "FAIL ${f:t}: a load cancelled because the screen left keeps its loading state for the next appearance, and any other cancellation is a failure with a message"; fail=1 }
done
grep -qF "?? \"Couldn't load the tracker.\"" $catalog || { print -r -- "FAIL the catalog's failure has words even when the error has none"; fail=1 }
grep -qF "?? \"Couldn't load trackers.\"" $home || { print -r -- "FAIL the Trackers home's failure has words even when the error has none"; fail=1 }
grep -qF 'Button("Try Again")' $catalog || { print -r -- "FAIL a catalog that failed to load offers Try Again"; fail=1 }
[[ $fail -eq 0 ]] && print "tracker catalog load: ok"
exit $fail

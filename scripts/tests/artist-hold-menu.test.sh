#!/bin/zsh
cd "${0:A:h}/../.."
fail=0
defs=$(grep -rn --include='*.swift' -E 'struct [A-Za-z]*ArtistMenu\b|struct [A-Za-z]*ArtistMenu[A-Za-z]*: View' Backroom | grep -v 'Tip\b')
[[ $(print -r -- "$defs" | grep -c .) -eq 1 ]] || { print -r -- "artists need one hold menu, found:"; print -r -- "$defs"; fail=1 }
grep -q 'contextMenu { ArtistMenu(' Backroom/Views/Trackers/HomeExploreView.swift || { print "holding an artist in Trackers shows no menu (owner, Dec 11: like Search results)"; fail=1 }
artistRow=$(sed -n '/kind == "artist"/,/case .ranked(let item) where item.kind == "playlist"/p' Backroom/Views/Search/SearchView+Rows.swift)
print -r -- "$artistRow" | grep -q 'ArtistMenu(' || { print "Search's artist rows show no hold menu"; fail=1 }
exit $fail

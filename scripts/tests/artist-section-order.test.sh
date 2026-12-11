#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
swiftc -o "$tmpdir/artist-section-order" Backroom/Views/Artist/ArtistSectionOrder.swift scripts/tests/artist-section-order/main.swift 2>&1 || exit 1
"$tmpdir/artist-section-order" || exit 1
fail=0
for f in Backroom/Views/Library/LibraryHome.swift Backroom/Views/Library/LibraryListsView.swift Backroom/Views/Stats/RadioView.swift Backroom/Views/Album/AlbumDetailView.swift Backroom/Views/NowPlaying/TrackDestination.swift; do
  if grep -n 'LocalArtistCatalogView(artistName:' $f; then print -r -- "$f opens the library artist view instead of the artist page (owner, Dec 11: one artist page)"; fail=1; fi
done
grep -q 'ArtistSectionOrder\|ArtistSectionStore' Backroom/Views/Artist/OnlineArtistView.swift || { print "the artist page doesn't follow the saved section order"; fail=1 }
grep -q 'Edit Sections' Backroom/Views/Artist/OnlineArtistView.swift || { print "the artist page's ••• menu has no Edit Sections"; fail=1 }
exit $fail

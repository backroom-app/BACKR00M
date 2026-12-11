#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
out=$tmpdir/library-pins-test
swiftc -o "$out" Backroom/Backend/Library/LibraryPinList.swift scripts/tests/library-pins/main.swift 2>&1 || exit 1
failed=0
"$out" || failed=1
header=$(awk '/^struct LibrarySectionHeader/ { on = 1 } on { print } on && /^}/ { exit }' Backroom/Views/Library/LibraryHome.swift)
if grep -rq 'LibrarySeeAllHeader' Backroom || grep -q 'Text("See All")' Backroom/Views/Library/LibraryHome.swift; then
  print "FAIL Library's section headers still say See All: the title and an arrow open the list (LibrarySectionHeader)"
  failed=1
elif [[ $(print -r -- "$header" | grep -c 'NavigationLink') -lt 2 ]]; then
  print "FAIL a Library section header opens its list from one spot only: the title and the arrow both open it, the space between them doesn't"
  failed=1
else
  print "ok   Library section headers are the title and an arrow, and both open the list"
fi
if grep -q 'AddToPlaylist.presentNew()' Backroom/Views/Library/LibraryHome.swift; then
  print "ok   with no playlists, the Playlists header shows + for a new playlist"
else
  print "FAIL with no playlists, the Playlists header offers to see all of nothing: show + (AddToPlaylist.presentNew())"
  failed=1
fi
if grep -q 'LibraryHomeShelves(' Backroom/Views/Library/LibraryHome.swift; then
  print "ok   Library's home shows each thing once and hides shelves that add nothing new (LibraryHomeShelves)"
else
  print "FAIL Library's home shows one single under Songs, Recently Added, Artists and Pinned: pick each shelf through LibraryHomeShelves"
  failed=1
fi
home=$(awk '/^struct LibraryHome:/ { mine = 1 } mine && /var body: some View/ { on = 1 } on { print } on && /^    }/ { exit }' Backroom/Views/Library/LibraryHome.swift)
if print -r -- "$home" | grep -q 'LibraryHomeShelves.home(' && ! print -r -- "$home" | grep -qE '^ *(artistsSection|songsSection)\('; then
  print "ok   the Library home picks its shelves through LibraryHomeShelves.home (Artists and Songs only with 10 Recently Added)"
else
  print "FAIL with little music the Library home still shows Artists and Songs: pick the shelves through LibraryHomeShelves.home(recentlyAdded:)"
  failed=1
fi
artists=$(awk '/func artistsSection/ { on = 1 } on { print } on && /^    }/ { exit }' Backroom/Views/Library/LibraryHome.swift)
if print -r -- "$artists" | grep -q 'TileGridView(columns: LibraryHomeShelves.artistColumns' && ! print -r -- "$artists" | grep -qE 'LibraryArtistTile|ArtworkGridTile|TileLabel'; then
  print "ok   Library's Artists shelf is photos only, 6 across, through TileGridView"
else
  print "FAIL Library's Artists shelf shows names or big tiles: photos only, LibraryHomeShelves.artistColumns across, through TileGridView"
  failed=1
fi
exit $failed

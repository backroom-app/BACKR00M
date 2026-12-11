#!/bin/zsh
cd "${0:A:h}/../.."
app=Backroom
artist=$app/Views/Artist/OnlineArtistView.swift
grep -q "ShelfPager.opening(" $artist || { print "albums opened from an artist-page section don't get that section's swipe order"; exit 1 }
sed -n '/private func pageAlbumCell/,/^    }/p' $artist | grep -q "OnlineAlbumVersionsPage(" && { print "an artist-page card still opens the regular/deluxe-only swipe instead of its section's order"; exit 1 }
grep -q "pagerArrows" $app/Views/Album/AlbumDetailView.swift || { print "the album page shows no arrows for the directions it can be swiped"; exit 1 }
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
swiftc -o "$tmpdir/album-shelf" $app/Views/Album/AlbumShelf.swift $app/Views/Shared/PagerPages.swift scripts/tests/album-shelf/main.swift 2>&1 || exit 1
"$tmpdir/album-shelf"

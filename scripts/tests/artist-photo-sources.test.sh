#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
out=$tmpdir/artist-photo-sources-test
swiftc -swift-version 6 -o "$out" Backroom/Backend/Search/ArtistPhotoRules.swift scripts/tests/artist-photo-sources/main.swift 2>&1 || exit 1
failed=0
"$out" || failed=1
need() { grep -q -- "$2" "$1" || { print -r -- "FAIL $3"; failed=1 } }
need Backroom/Backend/Search/ArtistPhotos.swift 'let flat = await isFlat(apple)' "Apple's photo is checked for a flat color (Kanye's black square) before it is used"
need Backroom/Backend/Search/ArtistPhotos.swift 'let commons = await commonsPhoto(name)' "a missing, blank or flat Apple photo falls back to a free Wikimedia Commons photo"
need Backroom/Backend/Search/ArtistPhotos.swift 'ArtworkDownload.data(for: request' "Wikidata and Commons answers come through ArtworkDownload"
need Backroom/Backend/Search/ArtistPhotos.swift 'version: 2' "the photo store moved to version 2, so saved black squares are checked again"
need Backroom/Backend/Search/ArtistPhotos.swift 'if let tracker = await TrackerArtistPhotos.photo(name)' "the tracker's photo comes after Commons and before album art"
need Backroom/Backend/Store/ImageStore.swift 'static func colors(of data: Data, side: Int)' "the flat check decodes through ImageStore"
need Backroom/Views/Artist/ArtistPhotoView.swift 'ArtistPhotoRules.albumCover(' "the album-art stand-in is the first of the artist's songs that has a cover"
need Backroom/Views/Artist/OnlineArtistView.swift 'factRow(label: "Photo", value: photoCredit)' "the artist page About credits the Commons photo"
mkdir -p $tmpdir/App/Views
print -r -- 'let u = URL(string: "https://upload.wikimedia.org/x.jpg")' > $tmpdir/App/Views/Other.swift
if AMR_GUARD_ROOT=$tmpdir scripts/artist-photo-one-path.sh App >/dev/null 2>&1; then
  print -r -- "FAIL the guard lets another file fetch artist photos from Wikimedia"; failed=1
fi
print -r -- 'let url = await TrackerArtistPhotos.photo(name)' > $tmpdir/App/Views/Other.swift
if AMR_GUARD_ROOT=$tmpdir scripts/artist-photo-one-path.sh App >/dev/null 2>&1; then
  print -r -- "FAIL the guard lets another file look up the tracker's artist photo"; failed=1
fi
exit $failed

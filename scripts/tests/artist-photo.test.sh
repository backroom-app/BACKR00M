#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
out=$tmpdir/artist-photo-test
swiftc -swift-version 6 -o "$out" Backroom/Backend/Search/ArtistPhotoRules.swift scripts/tests/artist-photo/main.swift 2>&1 || exit 1
failed=0
"$out" || failed=1
view=Backroom/Views/Artist/ArtistPhotoView.swift
photos=Backroom/Backend/Search/ArtistPhotos.swift
if grep -q 'for await .* in ArtistPhotos.finds(of: name)' $view && grep -q '\.yield(' $photos; then
  print "ok   an artist picture switches to the artist's photo as soon as any other place finds it"
else
  print "FAIL an artist picture whose own lookup found no photo keeps showing album art after another place (a pinned tile) finds the photo: ArtistPhotoView follows ArtistPhotos.finds(of:)"
  failed=1
fi
exit $failed

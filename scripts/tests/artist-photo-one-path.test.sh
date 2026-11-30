#!/bin/zsh
here=${0:A:h}
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
mkdir -p "$tmpdir/App/Views/Artist"
guard() { AMR_GUARD_ROOT=$tmpdir "$here/../artist-photo-one-path.sh" App >/dev/null }
print -r -- 'ArtworkView(url: url, size: side, circular: true, keepsOnDisk: true)' > "$tmpdir/App/Views/Artist/ArtistPhotoView.swift"
print -r -- 'ArtistPhotoView(name: name, size: 44)
ArtworkView(url: url, size: 56)' > "$tmpdir/App/Views/A.swift"
guard || { print "FAIL: shared artist photo flagged"; exit 1 }
print -r -- 'ArtworkView(url: artist.artworkURL, size: 56, circular: true)' > "$tmpdir/App/Views/A.swift"
guard && { print "FAIL: round artwork not caught"; exit 1 }
print -r -- 'ArtworkView(url: card.artworkURL, size: 99)
    .clipShape(Circle())' > "$tmpdir/App/Views/A.swift"
guard && { print "FAIL: clipped artwork not caught"; exit 1 }
print -r -- 'tracks.first { $0.libraryArtist == name }?.artworkURL' > "$tmpdir/App/Views/A.swift"
guard && { print "FAIL: own artist art lookup not caught"; exit 1 }
"$here/../artist-photo-one-path.sh" || { print "FAIL: an artist picture in the app still comes from album art"; exit 1 }
print "artist-photo-one-path: ok"

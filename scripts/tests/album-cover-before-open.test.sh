#!/bin/zsh
cd "${0:A:h}/../.."
fail=0
grep -q 'static func fetch(for album: LocalAlbum)' Backroom/Backend/Search/AlbumFactsStore.swift || { print -r -- "AlbumFactsStore.fetch(for:) is missing: the album page and the Library tiles share one Apple cover lookup"; fail=1; }
grep -q 'static func fillCover(of album: LocalAlbum)' Backroom/Backend/Search/AlbumFactsStore.swift || { print -r -- "AlbumFactsStore.fillCover(of:) is missing: a Library album without a cover looks it up before it is opened"; fail=1; }
grep -q 'guard album.artworkURL == nil' Backroom/Backend/Search/AlbumFactsStore.swift || { print -r -- "fillCover must look up only albums without a cover"; fail=1; }
grep -q 'AlbumFactsStore.fetch(for: album)' Backroom/Views/Album/LocalAlbumView.swift || { print -r -- "LocalAlbumView must get its facts from AlbumFactsStore.fetch(for:)"; fail=1; }
others=$(grep -rln 'albumFacts(forTrackID' Backroom --include='*.swift' | grep -v -e 'Backend/Search/AlbumFactsStore.swift' -e 'Backend/Search/AppleSearchSuggestions.swift' -e 'Debug/LaunchHooks.swift')
[[ -z $others ]] || { print -r -- "Apple album facts fetched outside AlbumFactsStore.fetch(for:):"; print -r -- "$others"; fail=1; }
for f in $(grep -rln 'ArtworkView(url: album.artworkURL' Backroom/Views/Library); do
  n=$(grep -c 'ArtworkView(url: album.artworkURL' $f)
  m=$(grep -c '\.albumCoverBeforeOpen(album)' $f)
  (( m >= n )) || { print -r -- "$f: a Library album tile without .albumCoverBeforeOpen(album) shows no cover until the album is opened"; fail=1; }
done
exit $fail

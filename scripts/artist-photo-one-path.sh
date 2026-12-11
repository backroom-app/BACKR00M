#!/bin/zsh
cd "${AMR_GUARD_ROOT:-${0:A:h}/..}"
root=${1:-Backroom}
files=(${(f)"$(find "$root" -name '*.swift' ! -name 'ArtistPhotoView.swift')"})
hits=$(grep -nE 'libraryArtist ==.*artworkURL' $files /dev/null)
if [[ -n "$hits" ]]; then
  print -r -- "Artist pictures come only from ArtistPhotoView(name:size:) (Views/Artist/ArtistPhotoView.swift): no own album-art lookup for an artist."
  print -r -- "$hits"
  exit 1
fi
sources=(${(f)"$(find "$root" -name '*.swift' ! -name 'ArtistPhotos.swift' ! -name 'ArtistPhotoRules.swift')"})
hits=$(grep -nE 'wikidata\.org|wikimedia\.org|ArtistPhotoFind\(|\.artistPhoto\(artistID:|TrackerArtistPhotos\.photo' $sources /dev/null)
if [[ -n "$hits" ]]; then
  print -r -- "Artist photos are found only in ArtistPhotos (Backend/Search/ArtistPhotos.swift): Apple's photo, then a free Wikimedia Commons photo, then the tracker's photo, then album art. No other photo source:"
  print -r -- "$hits"
  exit 1
fi

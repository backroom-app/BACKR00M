#!/bin/zsh
cd "${AMR_GUARD_ROOT:-${0:A:h}/..}"
root=${1:-AppleMusicReplica}
files=(${(f)"$(find "$root" -name '*.swift' ! -name 'ArtistPhotoView.swift')"})
hits=$(grep -nE 'circular: *true|libraryArtist ==.*artworkURL' $files /dev/null)
clipped=$(awk 'FNR == 1 { left = 0 }
  /ArtworkView\(/ { left = 3 }
  left > 0 && /clipShape\((Circle\(\)|\.circle)/ { print FILENAME ":" FNR ":" $0; left = 0 }
  { left-- }' $files /dev/null)
if [[ -n "$hits$clipped" ]]; then
  print -r -- "Artist pictures come only from ArtistPhotoView(name:size:) (Views/Artist/ArtistPhotoView.swift): no round ArtworkView and no own album-art lookup for an artist."
  [[ -n "$hits" ]] && print -r -- "$hits"
  [[ -n "$clipped" ]] && print -r -- "$clipped"
  exit 1
fi

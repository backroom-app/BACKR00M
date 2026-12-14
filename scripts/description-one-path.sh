#!/bin/zsh
cd "${AMR_GUARD_ROOT:-${0:A:h}/..}"
root=${1:-Backroom}
files=(${(f)"$(find "$root" -name '*.swift' ! -name 'DescriptionSource.swift' ! -name 'DescriptionLookup.swift' ! -name 'ArtistPhotos.swift')"})
hits=$(grep -nE 'wikipedia\.org|rest_v1/page/summary|From \[Wikipedia\]' $files /dev/null)
if [[ -n "$hits" ]]; then
  print -r -- "Album descriptions and artist bios come from one place: DescriptionSource (Core/Search) picks Apple, then Wikipedia; DescriptionLookup and ArtistPhotos fetch it. No other Wikipedia text:"
  print -r -- "$hits"
  exit 1
fi

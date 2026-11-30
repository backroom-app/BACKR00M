#!/bin/zsh
cd "${AMR_GUARD_ROOT:-${0:A:h}/..}"
hits=$(grep -rnE 'TrackDestination\.(album|artist)\(for:' AppleMusicReplica --include='*.swift' | grep -v 'LibraryJump\.shared\.open(await TrackDestination')
hits+=$(grep -rnE '\.sheet\(item: \$destination\)' AppleMusicReplica --include='*.swift')
if [[ -n "$hits" ]]; then
  print -r -- "Go to Album / Go to Artist close Now Playing and open the page in Library through LibraryJump.shared.open:"; print -r -- "$hits"; exit 1
fi
lookups=$(grep -rnE '"album\.\\\(key\)"|LocalSearchIndex\.shared\.songs\.contains' AppleMusicReplica --include='*.swift' | grep -v '^AppleMusicReplica/Backend/Library/MediaLibrary.swift:')
if [[ -n "$lookups" ]]; then
  print -r -- "A song's library album / artist comes from MediaLibrary.album(containing:) / artistName(for:) (folder albums have their own key):"; print -r -- "$lookups"; exit 1
fi
grep -q 'MCUISession.shared.setOpen(false)' AppleMusicReplica/Views/Library/LibraryJump.swift || { print -r -- "LibraryJump must also close the MCUI Now Playing (MCUISession.shared.setOpen(false))"; exit 1 }

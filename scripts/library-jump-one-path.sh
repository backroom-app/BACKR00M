#!/bin/zsh
cd "${0:A:h}/.."
hits=$(grep -rnE 'TrackDestination\.(album|artist)\(for:' AppleMusicReplica --include='*.swift' | grep -v 'LibraryJump\.shared\.open(await TrackDestination')
hits+=$(grep -rnE '\.sheet\(item: \$destination\)' AppleMusicReplica --include='*.swift')
if [[ -n "$hits" ]]; then
  print -r -- "Go to Album / Go to Artist close Now Playing and open the page in Library through LibraryJump.shared.open:"; print -r -- "$hits"; exit 1
fi

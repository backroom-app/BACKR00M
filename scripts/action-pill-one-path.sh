#!/bin/zsh
cd "${0:A:h}/.."
defs=$(grep -rn 'struct ActionPill' AppleMusicReplica --include='*.swift')
if [[ "$(print -r -- "$defs" | grep -c .)" -ne 1 ]]; then
  print -r -- "Define the big Play/Shuffle pill once (ActionPill), never a second copy:"; print -r -- "$defs"; exit 1
fi
old=$(grep -rn 'Label("Play Folder"' AppleMusicReplica --include='*.swift')
if [[ -n "$old" ]]; then
  print -r -- "Files Play/Shuffle must use ActionPill, not the old text-label buttons:"; print -r -- "$old"; exit 1
fi

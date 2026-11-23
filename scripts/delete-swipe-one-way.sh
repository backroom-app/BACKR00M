#!/bin/zsh
cd "${0:A:h}/.."
hits=$(grep -rnE 'swipeActions\(edge: \.trailing\)|swipeToDelete' AppleMusicReplica --include='*.swift' --exclude=ToolbarChrome.swift)
if [[ -n "$hits" ]]; then
  print -r -- "Trailing delete swipes use deleteSwipeAction (ToolbarChrome.swift), never swipeActions or swipeToDelete directly:"; print -r -- "$hits"; exit 1
fi

#!/bin/zsh
cd "${0:A:h}/.."
root="${1:-Backroom}"
hits=$(grep -rnE 'swipeActions\(|swipeToDelete|\.onDelete[ ({]' "$root" --include='*.swift' --exclude=ToolbarChrome.swift | grep -v '/MCUI/')
if [[ -n "$hits" ]]; then
  print -r -- "Swipe actions use songSwipeActions (song rows) or deleteSwipeAction (ToolbarChrome.swift): icon only, never swipeActions, onDelete or swipeToDelete directly:"; print -r -- "$hits"; exit 1
fi

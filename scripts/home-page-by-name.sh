#!/bin/zsh
cd "${AMR_GUARD_ROOT:-${0:A:h}/..}"
file=${1:-AppleMusicReplica/Views/Library/LibraryView.swift}
[[ -f $file ]] || { print -r -- "home-page-by-name: no file $file (moved? update this guard)"; exit 1 }
hits=$(/usr/bin/grep -nE '(libraryPage|neighbor|page|index) *(==|!=) *[0-9]|SwipePager\(count: *[0-9]' "$file")
if [[ -n "$hits" ]]; then
  print -r -- "Library, Social and Settings pages are picked by name through HomePage.shown (HomePage.swift), never by page number."
  print -r -- "$hits"; exit 1
fi

#!/bin/zsh
cd "${0:A:h}/../.."
fail=0
file=Backroom/Backend/Search/AlbumFactsStore.swift
body=$(awk '/static func isCatalog\(_ item: MediaItem\)/,/^    }/' $file)
[[ -n $body ]] || { print -r -- "FAIL: AlbumFactsStore.isCatalog(_:) is missing: it decides which songs take a saved Apple album cover"; fail=1; }
print -r -- "$body" | grep -q 'PlayArt.ownsArt(item)' || { print -r -- "FAIL: AlbumFactsStore.isCatalog counts tracker songs as Apple catalog songs, so a tracker song in an era named like a released album plays and is saved with the released cover (exclude them with PlayArt.ownsArt)"; fail=1; }
exit $fail

#!/bin/zsh
cd "${0:A:h}/../.."
app=Backroom
row=$app/Views/Album/AlbumSongRow.swift
column=$(sed -n '/Three overrides on the blank\/number rule/,/\.frame(minWidth: Design.Album.dividerNumberWidth/p' $row)
[[ -n $column ]] || { print "the song row's number column is gone"; exit 1 }
print -r -- "$column" | grep -q "isMusicVideo\|wantsVideo\|tv.music.note" && { print "a music video row swaps its track number for the tv icon: it keeps its number"; exit 1 }
title=$(sed -n '/HStack(spacing: Design.Album.dividerBadgeGap)/,/if showsExplicit/p' $row)
print -r -- "$title" | grep -q "if showsVideo" || { print "the music video icon doesn't sit right after the title like the explicit badge"; exit 1 }
grep -q 'extraKey: String { "\\(song.title)|\\(trailingReserve)|\\(showsExplicit)|\\(showsVideo)" }' $row || { print "the title's measured height is reused for a row whose badges differ"; exit 1 }
exit 0

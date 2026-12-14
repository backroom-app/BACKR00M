#!/bin/zsh
cd "${0:A:h}/../.."
app=$PWD/Backroom
fail=0
file=$app/Views/Social/SocialChatPage.swift
row=$(awk '/^struct SocialMessageRow/,/^}/' $file)
if ! print -r -- "$row" | grep -A2 'SocialSentSongCard(item: song)' | grep -q '\.songMenu(song)'; then
  print -r -- "FAIL holding a song sent in a chat shows the shared song menu (.songMenu(song)) (owner, Dec 14: can't long-press a song)"
  fail=1
fi
if ! print -r -- "$row" | grep -A2 'SocialRepliedCard(song: song' | grep -q '\.songMenu(finding: { await SocialPlay.item(for: song) })'; then
  print -r -- "FAIL holding a replied-to song in a chat shows the shared song menu (.songMenu(finding:) with SocialPlay.item(for:))"
  fail=1
fi
exit $fail

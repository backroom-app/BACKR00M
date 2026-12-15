#!/bin/zsh
cd "${0:A:h}/../.."
app=$PWD/Backroom
share=$app/Views/Social/SongShareSheet.swift
fail=0
outbox=$(awk '/^final class SongOutbox/,/^}/' $share)
if ! print -r -- "$outbox" | grep -q 'func send(_ item: MediaItem, to people: \[SocialPerson\], text: String, key: String)' || ! print -r -- "$outbox" | grep -q 'guard keys.first(key) else { return }'; then
  print -r -- "FAIL a song send carries one key, and a second send with the same key (a double tap) sends nothing (SentKeys; owner, Dec 8: idempotency key)"
  fail=1
fi
if ! grep -q '@State private var sendKey = UUID().uuidString' $share || ! grep -q 'key: sendKey)' $share; then
  print -r -- "FAIL the share sheet makes one key when it opens and sends with it"
  fail=1
fi
exit $fail

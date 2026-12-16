#!/bin/zsh
cd "${0:A:h}/../.."
source scripts/tests/lib/probe-tree.sh
app=$probe_root/Backroom
social=$app/Views/Social
fail=0
page=$(awk '/^struct SocialChatPage: View/,/^}/' $social/SocialChatPage.swift)
if ! print -r -- "$page" | grep -q 'person.live == nil ? SocialSample.messages(with: person) : \[\]' \
  || ! print -r -- "$page" | grep -q 'await SocialChats.thread(with: person)'; then
  print -r -- "FAIL a chat with a real friend reads its messages from the server and never shows the sample chat"
  fail=1
fi
send=$(print -r -- "$page" | awk '/    private func send\(\) \{/,/^    \}/')
if ! print -r -- "$send" | grep -q 'ChatSend.message(to: live, text: text, key: sent.id)' \
  || ! print -r -- "$send" | grep -q 'await !SocialChats.send(outgoing)' || ! print -r -- "$send" | grep -q 'messages.removeAll { $0.id == sent.id }'; then
  print -r -- "FAIL a chat message to a real friend goes to the server with its own key, and one that fails leaves the chat and goes back in the message bar"
  fail=1
fi
outbox=$(awk '/^final class SongOutbox/,/^}/' $social/SongShareSheet.swift)
if ! print -r -- "$outbox" | grep -q 'ChatSend.message(to: live, text: text, song: SocialChats.song(item)'; then
  print -r -- "FAIL a song sent from the share sheet to a real friend goes to the server, words or not"
  fail=1
fi
sheet=$(awk '/^private struct SocialReplySheet/,/^}/' $social/SocialInbox.swift)
if ! print -r -- "$sheet" | grep -q 'ChatSend.reaction(to: live, stamp: stamp' || ! print -r -- "$sheet" | grep -q 'ChatSend.message(to: live, text: text, song: ChatSong(title: song.title'; then
  print -r -- "FAIL the reply sheet sends a real friend its reaction or reply about the song"
  fail=1
fi
if grep -q 'ForEach(SocialSample.chats' $social/SocialView.swift || ! grep -q 'liveChats = await SocialChats.list()' $social/SocialView.swift; then
  print -r -- "FAIL signed in, Social lists your real chats (newest first), never the sample chats"
  fail=1
fi
service=$(awk '/    func send\(_ message: ChatOutgoing\) async throws/,/^    \}/' $app/Backend/Create/CreateService*.swift)
if ! print -r -- "$service" | grep -q 'on_conflict=sender,client_key' || ! print -r -- "$service" | grep -q 'resolution=ignore-duplicates'; then
  print -r -- "FAIL a send retried after a lost answer is kept once by the server (client_key, migration 20261215210200)"
  fail=1
fi
exit $fail

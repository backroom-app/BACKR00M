#!/bin/zsh
cd "${0:A:h}/../.."
app=$PWD/Backroom
fail=0
bar=$app/Views/Shared/MessageBar.swift
if [[ ! -f $bar ]] || ! grep -q '^struct MessageBar<Trailing: View>: View' $bar || ! grep -q '\.glassEffect(\.regular\.interactive(), in: \.capsule)' $bar; then
  print -r -- "FAIL the message bar is one shared view, MessageBar (Views/Shared/MessageBar.swift), with the Messages look (capsule, interactive glass) (owner, Dec 14)"
  fail=1
fi
if grep -rnE 'SocialComposer' Backroom --include='*.swift'; then
  print -r -- "FAIL Messages, replies and the share sheet use MessageBar, not their own composer"
  fail=1
fi
comments=$(awk '/private var composer: some View/,/^    }$/' Backroom/Views/NowPlaying/SongCommentsViews.swift)
if ! print -r -- "$comments" | grep -q 'MessageBar(placeholder: comments.replyTo == nil ? "Add a comment" : "Add a reply", draft: \$draft, send: send)' || print -r -- "$comments" | grep -q 'TextField('; then
  print -r -- "FAIL Now Playing's comment bar is the Messages bar (MessageBar), with no text field of its own"
  fail=1
fi
exit $fail

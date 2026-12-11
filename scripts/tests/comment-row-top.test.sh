#!/bin/zsh
cd "${0:A:h}/../.."
app=Backroom
f=$app/Views/NowPlaying/SongCommentsViews.swift
row=$(awk '/^struct SongCommentRow/ { inside = 1 } inside { print } inside && /^}$/ { exit }' $f)
fail=0
check() {
  print -r -- "$row" | grep -qE -- "$1" || { print -r -- "FAIL: $2"; fail=1 }
}
check 'SongCommentAvatar\(comment: comment, side: isReply \? 24 : 32\)$' "the comment row draws its picture"
print -r -- "$row" | grep -A1 -E 'SongCommentAvatar\(comment: comment, side: isReply \? 24 : 32\)$' | grep -qF '.padding(.top, nameCapTop)' \
  || { print -r -- "FAIL: the picture's top sits level with the name's top (SongCommentAvatar(...) then .padding(.top, nameCapTop))"; fail=1 }
print -r -- "$row" | grep -A1 -E '^ +likeButton$' | grep -qF '.padding(.top, nameCapTop)' \
  || { print -r -- "FAIL: the like heart's top sits level with the name's top (likeButton then .padding(.top, nameCapTop))"; fail=1 }
check 'font\.ascender - font\.capHeight' "nameCapTop is the name font's own space above its capitals (ascender - capHeight), so it follows Dynamic Type"
who=$(print -r -- "$row" | awk '/private var whoLine/ { inside = 1 } inside { print } inside && /^    }$/ { exit }')
print -r -- "$who" | awk '/HStack\(spacing: Design.Space.s\)/ { inside = 1 } inside { print } inside && /^            }$/ { exit }' | grep -qE '^ +chip\.frame\(height: 0\)$' \
  || { print -r -- "FAIL: on one line the version chip is centered on the name without pushing it down (chip.frame(height: 0) in whoLine's HStack)"; fail=1 }
[[ $fail -eq 0 ]] && print "comment-row-top: ok"
exit $fail

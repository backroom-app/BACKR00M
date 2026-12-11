#!/bin/zsh
cd "${0:A:h}/../.."
fail=0
dir=Backroom/Views/Social
inbox=$dir/SocialInbox.swift
grep -qE 'fullScreenCover\(item: \$opened\)' $inbox && { print -r -- "A reaction opens as a half sheet, not full screen"; fail=1 }
grep -qE '\.sheet\(item: \$opened\) \{ SocialReactionSheet\(' $inbox || { print -r -- "Inbox opens a reaction as SocialReactionSheet in a .sheet"; fail=1 }
sheet=$(awk '/^struct SocialReactionSheet/ {on=1} on {print} on && /^}/ {exit}' $inbox)
[[ -n $sheet ]] || { print -r -- "SocialReactionSheet is missing from $inbox"; fail=1 }
[[ $sheet != *'role: .close'* ]] || { print -r -- "The reaction sheet has no X: it closes by swiping down"; fail=1 }
[[ $sheet == *'SocialPersonTitle(person: reaction.person)'* ]] || { print -r -- "The reaction sheet's top bar shows the friend's picture and name like a chat (SocialPersonTitle)"; fail=1 }
[[ $sheet == *'.fittedSheetHeights()'* ]] || { print -r -- "The reaction sheet opens at its content's height"; fail=1 }
chat=$(awk '/^struct SocialChatPage/ {on=1} on {print} on && /^}/ {exit}' $dir/SocialChatPage.swift)
[[ $chat == *'SocialPersonTitle(person: person)'* ]] || { print -r -- "The chat page's top bar uses the same SocialPersonTitle"; fail=1 }
reply=$(awk '/^struct SocialReplySheet/ {on=1} on {print} on && /^}/ {exit}' $dir/SocialView.swift)
[[ $reply == *'SocialStamp.picks'* && $reply != *glassEffect* && $reply != *glassPill* ]] || { print -r -- "Reactions to pick have no glass behind them: the emoji is the button"; fail=1 }
picks=$(grep -E 'static let picks' $dir/SocialSample.swift)
python3 - "$picks" <<'PY' || fail=1
import re, sys
line = sys.argv[1]
picks = re.findall(r'"([^"]*)"', line)
glue = {0x200D, 0xFE0F} | set(range(0x1F3FB, 0x1F400))
bad = [p for p in picks if re.search(r'[A-Za-z]', p) or (0x200D not in map(ord, p) and len([c for c in p if ord(c) not in glue]) != 1)]
if not picks or bad or 'case no' in line:
    print("Every reaction is one emoji, never a word or a pair of emojis:", bad or line)
    sys.exit(1)
PY
grep -q 'Text("NO")' $dir/SocialSample.swift && { print -r -- "The NO word reaction is gone: reactions are emojis"; fail=1 }
exit $fail

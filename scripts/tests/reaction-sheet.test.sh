#!/bin/zsh
cd "${0:A:h}/../.."
fail=0
grep -qE 'fullScreenCover\(item: \$opened\)' Backroom/Views/Social/SocialInbox.swift && { print -r -- "A reaction opens as a half sheet, not full screen"; fail=1 }
grep -qE '\.sheet\(item: \$opened\) \{ SocialReplySheet\(reaction: ' Backroom/Views/Social/SocialInbox.swift || { print -r -- "Inbox opens a reaction in the one reply sheet (SocialReplySheet(reaction:)) in a .sheet"; fail=1 }
grep -qE '\.sheet\(item: \$replying\) \{ SocialReplySheet\(note: ' Backroom/Views/Social/SocialView.swift || { print -r -- "A note opens the same reply sheet (SocialReplySheet(note:))"; fail=1 }
reply_sheets() { grep -hoE '(^|[^A-Za-z0-9_])(struct|class|enum|actor|typealias)[[:space:]]+[A-Za-z_][A-Za-z0-9_]*' "$@" | awk '{print $NF}' | grep -E '(Reply|React)' | grep -E '(Sheet|Screen|Page|Panel|Popup|Popover|Modal)' | sort -u | tr '\n' ' ' }
for bad in SocialReplySheetView SocialReactionSheetHost SocialReactionSheet SocialNoteReplySheet ReplySheet ReactionSheet FriendReplySheet SocialSheetForReply ReplySheetBox SocialReplyPage; do
  for form in "private struct $bad: View {" "@MainActor struct $bad: View {" "final class $bad {" "enum $bad {" "actor $bad {" "typealias $bad = SocialReplySheet"; do
    found=$(print -r -- "struct SocialReplySheet: View {"$'\n'"$form" | reply_sheets)
    [[ $found == 'SocialReplySheet ' ]] && { print -r -- "The one-reply-screen check misses a second sheet declared '$form'"; fail=1 }
  done
done
[[ $(print -r -- "struct SocialReplySheet: View {"$'\n'"struct SocialReactionRow: View {" | reply_sheets) == 'SocialReplySheet ' ]] || { print -r -- "The one-reply-screen check flags SocialReplySheet itself or a row"; fail=1 }
sheets=$(reply_sheets -r Backroom)
[[ $sheets == 'SocialReplySheet ' ]] || { print -r -- "One reply screen (owner, Dec 12: there's actually 2 reply screens): SocialReplySheet is the only reply or reaction sheet, screen, page, panel or popup in the app, found: $sheets"; fail=1 }
sheet=$(awk '/^struct SocialReplySheet/ {on=1} on {print} on && /^}/ {exit}' Backroom/Views/Social/SocialInbox.swift)
[[ -n $sheet ]] || { print -r -- "SocialReplySheet is missing from Backroom/Views/Social/SocialInbox.swift"; fail=1 }
[[ $sheet != *'role: .close'* ]] || { print -r -- "The reply sheet has no X: it closes by swiping down"; fail=1 }
[[ $sheet == *'SocialPersonTitle(person: person)'* ]] || { print -r -- "The reply sheet's top bar shows the friend's picture and name like a chat (SocialPersonTitle)"; fail=1 }
[[ $sheet == *'SocialStamp.picks'* ]] || { print -r -- "Both paths can react back with an emoji (review P6: the stamp grid was lost on the Inbox path)"; fail=1 }
[[ $sheet == *'init(person: SocialPerson, song: SocialSong)'* ]] && { print -r -- "No dead way into the reply sheet: it opens from a note or a reaction"; fail=1 }
[[ $sheet == *'.fittedSheetHeights()'* ]] || { print -r -- "The reaction sheet opens at its content's height"; fail=1 }
chat=$(awk '/^struct SocialChatPage/ {on=1} on {print} on && /^}/ {exit}' Backroom/Views/Social/SocialChatPage.swift)
[[ $chat == *'SocialPersonTitle(person: person)'* ]] || { print -r -- "The chat page's top bar uses the same SocialPersonTitle"; fail=1 }
[[ $sheet == *'SocialStamp.picks'* && $sheet != *glassEffect* && $sheet != *glassPill* ]] || { print -r -- "Reactions to pick have no glass behind them: the emoji is the button"; fail=1 }
picks=$(grep -E 'static let picks' Backroom/Views/Social/SocialSample.swift)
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
grep -q 'Text("NO")' Backroom/Views/Social/SocialSample.swift && { print -r -- "The NO word reaction is gone: reactions are emojis"; fail=1 }
[[ $sheet == *'SocialComposer('* ]] || { print -r -- "Tapping a reaction opens the reply itself: the reply sheet has the message bar (owner, Dec 12)"; fail=1 }
footer=$(print -r -- "$sheet" | awk '/} footer: \{/ {on=1; next} on && /^            }/ {exit} on {print}')
[[ $footer == *'SocialComposer('* && $footer != *'.padding'* ]] || { print -r -- "The reply bar sits in SheetBottomStack, which already pads its footer: no second padding on the message bar (one bottom spacing; review2-8)"; fail=1 }
[[ $sheet == *'Button("Reply")'* ]] && { print -r -- "One reply screen: the reply sheet does not open a second reply sheet behind a Reply button (owner, Dec 12)"; fail=1 }
row=$(awk '/^struct SocialReactionRow/ {on=1} on {print} on && /^}/ {exit}' Backroom/Views/Social/SocialInbox.swift)
[[ $row == *'SocialPlay.play('* ]] && { print -r -- "Tapping a notification opens the reply, it does not play the song (owner, Dec 12); the song plays from the reply"; fail=1 }
exit $fail

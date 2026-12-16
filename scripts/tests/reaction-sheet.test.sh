#!/bin/zsh
cd "${0:A:h}/../.."
fail=0
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
grep -qE 'fullScreenCover\(item: \$opened\)' Backroom/Views/Social/SocialInbox.swift && { print -r -- "A reaction opens as a half sheet, not full screen"; fail=1 }
app=Backroom
inbox=$app/Views/Social/SocialInbox.swift
social=$app/Views/Social/SocialView.swift
reply=$(awk '/^enum SocialReply: Identifiable/ {on=1} on {print} on && /^}/ {exit}' $inbox)
[[ $reply == *'case note(SocialNote)'* && $reply == *'case reaction(SocialReaction)'* ]] || { print -r -- "FAIL what a reply opens on is one type, SocialReply, a note or a reaction (review M9)"; fail=1 }
route=$(awk '/^extension View \{/ {on=1; text=""} on {text=text $0 "\n"} on && /^}/ {on=0; if (text ~ /func socialReply\(/) {printf "%s", text; exit}}' $inbox)
want='extension View {
    func socialReply(_ reply: Binding<SocialReply?>) -> some View {
        self.sheet(item: reply) { SocialReplySheet($0) }
    }
}'
[[ $route == $want ]] || { print -r -- "FAIL every reply opens through one route, .socialReply, which shows the one reply sheet as a sheet and nothing else (review M9); found:"; print -r -- "$route"; fail=1 }
grep -qxE 'private struct SocialReplySheet: View \{' $inbox || { print -r -- "FAIL the reply sheet is private to its file, so the compiler stops it being shown anywhere but the route (review M9)"; fail=1 }
[[ $(grep -c 'SocialReplySheet(' $inbox) == 1 ]] || { print -r -- "FAIL the reply sheet is built only by the route"; fail=1 }
grep -qE '@State private var opened: SocialReply\?' $inbox && grep -qF 'opened = .reaction(reaction)' $inbox && grep -qF '.socialReply($opened)' $inbox \
  || { print -r -- "FAIL Inbox opens a reaction through the reply route (.socialReply with .reaction)"; fail=1 }
grep -qE '@State private var replying: SocialReply\?' $social && grep -qF 'replying = .note($0)' $social && grep -qF '.socialReply($replying)' $social \
  || { print -r -- "FAIL a note opens the same reply sheet through the reply route (.socialReply with .note)"; fail=1 }
held() {
  python3 - "$1" <<'PY'
import os, re, sys
root = sys.argv[1]
files = [os.path.join(d, n) for d, _, ns in os.walk(root) for n in ns if n.endswith(".swift")]
if not files:
    print(f"{root}: no Swift files"); sys.exit(1)
bad = []
for f in files:
    t = open(f).read()
    for m in re.finditer(r"\b(?:var|let)\s+(\w+)\s*:\s*(?:Optional<\s*)?(SocialNote|SocialReaction|SocialReply)\b\s*(\?|>)", t):
        line = t.count("\n", 0, m.start()) + 1
        name, kind = m.group(1), m.group(2)
        if kind != "SocialReply":
            bad.append(f"{f}:{line}: {name} holds an optional {kind}, which a screen opens on; a reply holds a SocialReply and opens through .socialReply")
            continue
        uses = [u for u in re.finditer(r"\$" + name + r"\b", t)]
        through = [u for u in re.finditer(r"\.socialReply\(\$" + name + r"\)", t)]
        if len(uses) != len(through) or not through:
            bad.append(f"{f}:{line}: {name} holds a SocialReply that opens somewhere other than .socialReply")
for b in bad:
    print(b)
sys.exit(1 if bad else 0)
PY
}
mkdir -p $tmpdir/held/bad $tmpdir/held/good
cat > $tmpdir/held/bad/Bad.swift <<'SWIFT'
struct NoteHost: View {
    @State private var tapped: SocialNote?
    @State private var shown: Optional<SocialReaction>
    @State private var answer: SocialReply?
    @State private var twice: SocialReply?
    var body: some View {
        List {}
            .sheet(item: $answer) { ReplyCover($0) }
            .socialReply($twice)
            .fullScreenCover(item: $twice) { ReplyCover($0) }
    }
}
SWIFT
cat > $tmpdir/held/good/Good.swift <<'SWIFT'
struct NoteHost: View {
    @State private var replying: SocialReply?
    let note: SocialNote
    var body: some View {
        List {}.socialReply($replying)
    }
}
SWIFT
out=$(held $tmpdir/held/bad)
for want in 'tapped holds an optional SocialNote' 'shown holds an optional SocialReaction' 'answer holds a SocialReply that opens somewhere other' 'twice holds a SocialReply that opens somewhere other'; do
  [[ $out == *$want* ]] || { print -r -- "FAIL the reply-route check misses: $want"; fail=1 }
done
out=$(held $tmpdir/held/good) || { print -r -- "FAIL the reply-route check flags a reply opened through the route:"; print -r -- "$out"; fail=1 }
held $tmpdir/held/none >/dev/null 2>&1 && { print -r -- "FAIL the reply-route check passes a folder with no Swift files"; fail=1 }
out=$(held $app) || { print -r -- "FAIL every reply opens through the reply route (owner, Dec 12: there's actually 2 reply screens; review M9):"; print -r -- "$out"; fail=1 }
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
sheet=$(awk '/^private struct SocialReplySheet/ {on=1} on {print} on && /^}/ {exit}' Backroom/Views/Social/SocialInbox.swift)
[[ -n $sheet ]] || { print -r -- "FAIL SocialReplySheet is missing from $inbox"; fail=1 }
[[ $sheet != *'role: .close'* ]] || { print -r -- "The reply sheet has no X: it closes by swiping down"; fail=1 }
[[ $sheet == *'SocialPersonTitle(person: person)'* ]] || { print -r -- "The reply sheet's top bar shows the friend's picture and name like a chat (SocialPersonTitle)"; fail=1 }
[[ $sheet == *'SocialStampGrid(react: react)'* ]] || { print -r -- "Both paths can react back with an emoji (review P6: the stamp grid was lost on the Inbox path)"; fail=1 }
[[ $(print -r -- "$sheet" | grep -c 'init(') == 1 && $sheet == *'    init(_ reply: SocialReply) {'* ]] || { print -r -- "FAIL one way into the reply sheet: init(_ reply: SocialReply), a note or a reaction"; fail=1 }
[[ $sheet == *'.fittedSheetHeights()'* ]] || { print -r -- "The reaction sheet opens at its content's height"; fail=1 }
chat=$(awk '/^struct SocialChatPage/ {on=1} on {print} on && /^}/ {exit}' Backroom/Views/Social/SocialChatPage.swift)
[[ $chat == *'SocialPersonTitle(person: person)'* ]] || { print -r -- "The chat page's top bar uses the same SocialPersonTitle"; fail=1 }
stampgrid=$(awk '/^private struct SocialStampGrid/ {on=1} on {print} on && /^}/ {exit}' Backroom/Views/Social/SocialInbox.swift)
[[ $stampgrid == *'SocialStamp.picks'* && $stampgrid != *glassEffect* && $stampgrid != *glassPill* && $sheet != *glassEffect* && $sheet != *glassPill* ]] || { print -r -- "Reactions to pick have no glass behind them: the emoji is the button"; fail=1 }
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
[[ $sheet == *'MessageBar('* ]] || { print -r -- "Tapping a reaction opens the reply itself: the reply sheet has the message bar (owner, Dec 12)"; fail=1 }
footer=$(print -r -- "$sheet" | awk '/} footer: \{/ {on=1; next} on && /^            }/ {exit} on {print}')
[[ $footer == *'MessageBar('* && $footer != *'.padding'* ]] || { print -r -- "The reply bar sits in SheetBottomStack, which already pads its footer: no second padding on the message bar (one bottom spacing; review2-8)"; fail=1 }
[[ $sheet == *'Button("Reply")'* ]] && { print -r -- "One reply screen: the reply sheet does not open a second reply sheet behind a Reply button (owner, Dec 12)"; fail=1 }
row=$(awk '/^struct SocialReactionRow/ {on=1} on {print} on && /^}/ {exit}' Backroom/Views/Social/SocialInbox.swift)
[[ $row == *'SocialPlay.play('* ]] && { print -r -- "Tapping a notification opens the reply, it does not play the song (owner, Dec 12); the song plays from the reply"; fail=1 }
exit $fail

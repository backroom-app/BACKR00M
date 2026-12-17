#!/bin/zsh
cd "${0:A:h}/../.."
# :A resolves symlinks (macOS temp dirs sit under /var -> /private/var, and BSD cpio won't extract through a symlink).
tmpdir=$(mktemp -d) || exit 1; tmpdir=${tmpdir:A}; trap 'rm -rf "$tmpdir"' EXIT
python3 scripts/picture-card-guard.py . || exit 1
python3 scripts/continuous-corners.py . || exit 1
git ls-files Backroom scripts docs | cpio -pdm --quiet "$tmpdir" 2>/dev/null || { git ls-files Backroom scripts docs | while read f; do mkdir -p "$tmpdir/${f:h}"; cp "$f" "$tmpdir/$f"; done }
git -C "$tmpdir" init -q && git -C "$tmpdir" add -A
check() {
  local file=$1 from=$2 to=$3 guard=$4 why=$5
  cp "$file" "$tmpdir/saved"
  python3 -c 'import sys; p,a,b=sys.argv[1:]; s=open(p).read(); assert a in s, a; open(p,"w").write(s.replace(a,b,1))' "$tmpdir/$file" "$from" "$to" || { print "$why: the planted change no longer applies"; exit 1 }
  python3 $guard "$tmpdir" >/dev/null && { print "$why"; exit 1 }
  cp "$tmpdir/saved" "$tmpdir/$file"
}
check Backroom/Views/Social/SocialChatPage.swift 'fit: .card' 'fit: .person' scripts/picture-card-guard.py "guard missed art in a picture card that left the card rule"
check Backroom/Views/Social/SocialInbox.swift 'size: PictureCardLook.recap.side, fit: .card' 'size: PictureCardLook.recap.side' scripts/picture-card-guard.py "guard missed art in a picture card with no fit"
check Backroom/Views/Settings/SettingRow.swift '{ .card }' '{ .person }' scripts/picture-card-guard.py "guard missed list-box row art that left the card rule"
check Backroom/Views/Social/SongShareSheet.swift '.picture(Self.coverSide, .card)' '.picture(Self.coverSide, .inCard(corner: 26, inset: 8))' scripts/picture-card-guard.py "guard missed a hand-set box corner (.inCard)"
check Backroom/Views/Library/PlaylistsView.swift ', style: .continuous' '' scripts/continuous-corners.py "guard missed a plain (non-squircle) rounded corner"
check Backroom/Views/Social/SocialChatPage.swift 'PictureCard(look: .replied,' 'PictureCard(side: 40,' scripts/picture-card-guard.py "guard missed a picture card with its own side instead of a look"
check Backroom/Views/History/HistorySongSection.swift '.pictureBoxRow(.historyRow, shown' '.pictureBoxRow(44, shown' scripts/picture-card-guard.py "guard missed a boxed row with its own side instead of a look"
check Backroom/Views/Settings/BackendSettingsView.swift 'PictureCardLook.account.nest.padding' 'Picture.card(60).padding' scripts/picture-card-guard.py "guard missed a card padding read around its look"
check Backroom/Views/Shared/PictureCardLooks.swift 'spacing: Design.Space.ml, textGap: Design.Social.repliedCardGap' 'spacing: Design.Space.l, textGap: Design.Social.repliedCardGap' scripts/picture-card-guard.py "guard missed docs/PICTURE-CARDS.md going out of date"
print "picture-card-guard: all passed"

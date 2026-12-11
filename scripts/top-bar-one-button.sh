#!/bin/zsh
cd "${AMR_GUARD_ROOT:-${0:A:h}/..}"
root=${1:-Backroom}
baseline=${0:A:h}/top-bar-one-button.baseline
current=$(grep -rnE 'HeaderTrailingIcon\(|HeaderTrailingGlyph\(|\.circularEllipsisChrome\(\)' "$root" --include='*.swift' \
  | grep -v '/ToolbarChrome.swift:' | sed -E 's/^([^:]+):[0-9]+:[[:space:]]*/\1: /' | sort -u)
new=$(comm -13 <(sort -u "$baseline" 2>/dev/null) <(print -r -- "$current") | grep -v '^$')
if [[ -n "$new" ]]; then
  print -r -- "Top-bar buttons are TopBarButton / TopBarMenu (ToolbarChrome.swift), sized by the system like the Stats tab: no hand-sized glass (HeaderTrailingIcon, HeaderTrailingGlyph, circularEllipsisChrome)."
  print -r -- "$new"; exit 1
fi
spaced=$(grep -rn -A1 -E 'ToolbarItem\(placement: *\.(topBarLeading|topBarTrailing)' "$root" --include='*.swift' \
  | grep -v '/MCUI/' | grep -E '^[^:]+-[0-9]+-[[:space:]]*[HVZ]Stack\(')
if [[ -n "$spaced" ]]; then
  print -r -- "Top-bar buttons sit side by side in a ToolbarItemGroup, spaced by the system: no hand-spaced stack inside a top-bar item."
  print -r -- "$spaced"; exit 1
fi
bare=$(grep -rnE 'look: *\.plain' "$root" --include='*.swift' | grep -vE '/LyricsPane\.swift:[0-9]+:.*label: "(Try different lyrics|Attach lyrics to this song)"|/LyricsPane\.swift:[0-9]+:.*"Unpin these lyrics"')
if [[ -n "$bare" ]]; then
  print -r -- "Top-bar icons sit in the system glass circle (TopBarButton with no look). Only the lyrics header's Try different lyrics, star and paperclip stay bare (owner, Nov 30)."
  print -r -- "$bare"; exit 1
fi
handmade=$(grep -rn -A3 -E 'ToolbarItem(Group)?\(' "$root" --include='*.swift' | grep -E 'look: *\.(clearGlass|blueGlass)|buttonStyle\(\.plain\)|glassEffect\(')
if [[ -n "$handmade" ]]; then
  print -r -- "Top-bar icons use the system glass (TopBarButton / TopBarMenu with no look): no hand-made or missing glass inside a toolbar item."
  print -r -- "$handmade"; exit 1
fi
barbg=$(grep -rnE 'hideToolbarBackground|usesToolbarBackgroundSetting|toolbarBackground(Visibility)?\(' "$root" --include='*.swift' | grep -v '/MCUI/' | grep -vE 'toolbarBackgroundVisibility\(\.hidden, for: \.navigationBar\)')
if [[ -n "$barbg" ]]; then
  print -r -- "The top bar never shows a background (owner, Nov 30): no switch for it and no way to show it. Use hidesToolbarBackground() (ToolbarChrome.swift); the icons keep their own glass."
  print -r -- "$barbg"; exit 1
fi
sized=$( { grep -rn -A6 -E 'ToolbarItem(Group)?\(' "$root" --include='*.swift' | grep -E 'SocialAvatar\(.*side: *[0-9]'; grep -rn -A8 -E 'Image\((systemName|icon|barIcon): "xmark"\)' "$root" --include='*.swift' | grep -E 'glassEffect\(.*in: *(\.circle|Circle\(\))'; } )
if [[ -n "$sized" ]]; then
  print -r -- "Top-bar pictures are TopBarSize.glass, the glass buttons' size, and close buttons are the system close button: no hand-sized pictures or hand-made glass circles in a top bar."
  print -r -- "$sized"; exit 1
fi
for f in Views/Stats/RadioView.swift Views/Library/LibraryView.swift Views/Library/LibraryAlbumOrdering.swift; do
  grep -qE 'TopBar(Button|Menu|Checkmark)\(' "$root/$f" || { print -r -- "$f: its top-bar buttons must use TopBarButton, TopBarMenu or TopBarCheckmark, like Stats."; exit 1 }
done

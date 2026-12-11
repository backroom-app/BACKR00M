#!/bin/zsh
cd "${0:A:h}/.."
mode=check
if [[ "$1" == "--write-baseline" ]]; then mode=write; shift; fi
root=${1:-Backroom/Views/Social}
baseline=${SOCIAL_LOOK_BASELINE:-scripts/social-look.baseline}
current=$(find "$root" -name '*.swift' -exec awk '
  FNR == 1 { inbg = 0 }
  { s = $0; gsub(/^[ \t]+|[ \t]+$/, "", s) }
  s ~ /^\/\// { next }
  /\.lineLimit\(1\)|\.truncationMode\(/ { print FILENAME "\tname ends in dots\t" s; next }
  /(^|[^A-Za-z0-9_])(Button|NavigationLink)\([^{]*"(Add Friend|Add|Friends|Friend|Requested|Accept|Message)"/ { print FILENAME "\tfriend state in words\t" s; next }
  /sheetHeights\(\[\.large\]\)/ { print FILENAME "\tsheet opens full screen\t" s; next }
  inbg { bgdepth += gsub(/[({]/, "&") - gsub(/[)}]/, "&"); if (/(^|[^A-Za-z0-9_.])(Color)?\.black([^A-Za-z0-9_]|$)/) print FILENAME "\thard-coded black\t" s; if (bgdepth <= 0) inbg = 0; next }
  /\.background[ ({].*\.black([^A-Za-z0-9_]|$)/ { print FILENAME "\thard-coded black\t" s; next }
  /\.background[ \t]*\{[ \t]*$/ { inbg = 1; bgdepth = 1; next }
' {} + | grep -v '^$' | sort -u)
if [[ "$mode" == write ]]; then
  print -r -- "$current" > "$baseline"; exit 0
fi
new=$(comm -13 <(sort -u "$baseline") <(print -r -- "$current") | grep -v '^$')
if [[ -n "$new" ]]; then
  print -r -- "Social screens: names fade out with TileLabel instead of ending in dots, friend states are FriendSymbol icons (never the words), Social sheets open half height first (.socialSheet()), and pages use the sheet's own background, not a hard-coded black:"
  print -r -- "$new"; exit 1
fi

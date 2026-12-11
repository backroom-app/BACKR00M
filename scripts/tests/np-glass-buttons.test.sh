#!/bin/zsh
cd "${0:A:h}/../.."
app=Backroom
np=$app/Views/NowPlaying
fail=0
block() { awk -v start="$2" 'index($0, start) { inside = 1 } inside { print } inside && /^    }$/ { exit }' "$1" }
need() {
  local text=$1 want=$2 what=$3
  print -r -- "$text" | grep -qF -- "$want" || { print -r -- "FAIL: $what uses $want"; fail=1 }
}
plain() {
  local text=$1 what=$2
  print -r -- "$text" | grep -qF -- '.playerGlyph(in: ' || { print -r -- "FAIL: $what is a plain glyph (.playerGlyph(in:)), no glass behind it"; fail=1 }
  if print -r -- "$text" | grep -qE '\.playerGlass\(|\.glassEffect\('; then print -r -- "FAIL: $what has glass behind it; Now Playing's star, ••• and comment button are plain glyphs"; fail=1; fi
}
grep -q 'func playerGlass<S: Shape>(in shape: S, on: Bool = false)' $np/PressStyles.swift || { print -r -- "FAIL: the shared Now Playing glass (playerGlass in PressStyles.swift) is missing"; fail=1 }
grep -q 'func playerGlyph<S: Shape>(in shape: S)' $np/PressStyles.swift || { print -r -- "FAIL: the shared plain Now Playing glyph (playerGlyph in PressStyles.swift) is missing"; fail=1 }
need "$(block $np/QueueListView.swift 'private func modePill(')" '.playerGlass(in: Capsule(), on: active)' "each of the four queue buttons (shuffle, repeat, repeat one, crossfade)"
plain "$(awk '/Image\(icon: FavoriteSymbol.state\(isFav\)\)/ { inside = 1 } inside { print } inside && /\.buttonStyle/ { exit }' $np/QueueListView.swift)" "the queue header star"
plain "$(block $np/PlaybackMenuContent.swift 'struct PlayerDotMenuButton')" "the queue header •••"
plain "$(block $np/NowPlayingView.swift 'private var titleActions')" "Now Playing's star and •••"
[[ $(block $np/NowPlayingView.swift 'private var titleActions' | grep -cF '.playerGlyph(in: Circle())') -ge 2 ]] || { print -r -- "FAIL: both Now Playing's star and ••• are plain glyphs (.playerGlyph(in: Circle()))"; fail=1 }
plain "$(awk '/^struct SongCommentCountButton/ { inside = 1 } inside { print } inside && /^}$/ { exit }' $np/SongCommentsViews.swift)" "the comment button"
need "$(awk '/^struct SongCommentTimeButton/ { inside = 1 } inside { print } inside && /^}$/ { exit }' $np/SongCommentsViews.swift)" '.playerGlass(in: Capsule(), on: attached != nil)' "the comment bar's time button"
need "$(block $np/SongCommentsViews.swift 'private var composer: some View')" '.playerGlass(in: RoundedRectangle(cornerRadius: Design.NowPlaying.commentComposerCorner, style: .continuous))' "the add-comment bar"
flat=$(for f in $np/QueueListView.swift $np/SongCommentsViews.swift $np/NowPlayingView.swift $np/PlaybackMenuContent.swift; do
  awk -v f="$f" '/func chipLook\(\)/ { skip = 1 } !skip && !/opacity\(glow\)/ && /\.background\((Circle|Capsule|RoundedRectangle)\([^)]*\)\.fill\(\.white\.opacity/ { print f ":" NR ": " $0 } skip && /^    }$/ { skip = 0 }' "$f"
done)
if [[ -n $flat ]]; then print -r -- "FAIL: flat see-through fills behind Now Playing buttons; use .playerGlass(in:on:) or a plain glyph instead:"; print -r -- "$flat"; fail=1; fi
if grep -n 'backgroundColor = AccessoryCircle' $np/PlaybackMenuContent.swift; then print -r -- "FAIL: the ••• draws a flat UIKit circle; it is a plain glyph"; fail=1; fi
[[ $fail -eq 0 ]] && print "np-glass-buttons: ok"
exit $fail

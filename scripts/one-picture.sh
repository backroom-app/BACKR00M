#!/bin/zsh
cd "${0:A:h}/.."
mode=check
if [[ "$1" == "--write-baseline" ]]; then mode=write; shift; fi
root=${1:-Backroom}
baseline=${ONE_PICTURE_BASELINE:-scripts/one-picture.baseline}
files=(${(f)"$(find "$root" -name '*.swift' ! -path '*/Views/MCUI/*' ! -path '*/Views/Settings/Chroma/*' \
  ! -name 'Picture.swift' ! -name 'ArtworkView.swift')"})
current=$( (( ${#files} )) && awk '
  function trim(s) { gsub(/^[ \t]+|[ \t]+$/, "", s); return s }
  function hit(why) { print FILENAME "\t" why "\t" trim($0) }
  FNR == 1 { art = 0; raw = 0 }
  { line = $0; sub(/\/\/.*/, "", line); t = trim(line) }
  t !~ /^\./ { art = 0; if (t !~ /^\.?resizable|^$/) raw = 0 }
  line ~ /clipShape\((Circle\(\)|\.circle\))/ { hit("round clip") }
  line ~ /(^|[^A-Za-z0-9_])(circular|round): / { hit("round picture flag") }
  line ~ /InitialCircle|artworkOutline\(|circleArtworkOutline/ { hit("old round or hand-edged picture") }
  art && line ~ /Circle\(\)|RoundedRectangle\(cornerRadius:|\.cornerRadius\(/ && line !~ /Picture\.(corner|ring)\(/ { hit("hand shape on a picture") }
  raw && line ~ /clipShape\(|\.cornerRadius\(|\.mask/ { hit("raw image clipped by hand") }
  line ~ /(ArtworkView|ArtistPhotoView|SocialAvatar|AvatarImage|InitialPicture|SocialCover|MosaicArtworkView)\(/ { art = 1 }
  line ~ /Image\(uiImage:|Image\(decorative:|AsyncImage\(|Image\(cgImage:/ && line !~ /UIImage\(cgImage:/ { raw = 1 }
  line ~ /\.picture\(/ { raw = 0 }
' $files | sort -u)
shared=$root/Views/Shared/ArtworkView.swift
approved='struct PictureEdge: ViewModifier {
let side: CGFloat
var fit: PictureFit = .alone
@ViewBuilder
func body(content: Content) -> some View {
if fit == .cell {
content
} else {
content.glassEffect(.clear, in: RoundedRectangle(cornerRadius: Picture.corner(side, fit), style: .continuous))
}
}
}'
if [[ -f $shared ]]; then
  edge=$(awk '/^struct PictureEdge/ { on = 1 } on { print } on && /^}/ { exit }' $shared)
  if [[ $edge != *'.glassEffect('* || $edge == *strokeBorder* || $edge == *LinearGradient* ]]; then
    current=$(print -r -- "$current"; print -r -- "$shared	drawn picture edge	PictureEdge is not real Liquid Glass (.glassEffect on the picture, no hand-drawn gradient line)")
  elif [[ $edge == *'.mask { PictureRim('* ]]; then
    current=$(print -r -- "$current"; print -r -- "$shared	glass over picture	PictureEdge lays a glass ring over the picture: put the glass behind it (content.glassEffect), like the Social top-bar picture of Dec 5")
  elif [[ $edge == *'Color.clear'* || $edge != *'content.glassEffect('* ]]; then
    current=$(print -r -- "$current"; print -r -- "$shared	glass warps picture	PictureEdge's glass covers the whole picture and bends it: put the glass behind the picture (content.glassEffect)")
  elif [[ $(print -r -- "$edge" | sed -e 's/^[[:space:]]*//' -e 's/[[:space:]]*$//' -e '/^$/d') != "$approved" ]]; then
    current=$(print -r -- "$current"; print -r -- "$shared	picture edge is not the approved one	PictureEdge is exactly the glass behind the picture (content.glassEffect with the picture's corner), with nothing laid over it and no drawn line")
  fi
fi
if [[ "$mode" == write ]]; then
  print -r -- "$current" > "$baseline"; exit 0
fi
new=$(comm -13 <(sort -u "$baseline") <(print -r -- "$current") | grep -v '^$')
if [[ -n "$new" ]]; then
  print -r -- "Every picture (album art, artist photos, profile pictures, initials) is a rounded square whose corner is a fixed share of its size, with the liquid glass edge, from one piece: ArtworkView, or .picture(side) / .picture(width:height:) and PictureFit (Core/Shared/Picture.swift, ArtworkView.swift). No circles, no hand corners or clips on a picture; a ring around one uses Picture.ring(around:padding:). Existing cases are in scripts/one-picture.baseline."
  print -r -- "$new"; exit 1
fi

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
if [[ -f $shared ]]; then
  pic=$(awk '/func picture\(width:/,/^    }/' $shared)
  glass=$(awk '/^struct PictureGlass/,/^}/' $shared)
  why=()
  grep -qE 'PictureEdge|PictureRim' $shared && why+=("no PictureEdge or rim")
  [[ $pic == *'.overlay { PictureGlass(side: side, fit: fit) }'* ]] || why+=(".picture(width:height:) lays PictureGlass over the image")
  [[ $pic == *glassEffect* ]] && why+=("no glass behind or on the image itself")
  [[ $glass == *'.glassEffect(.clear, in: RoundedRectangle(cornerRadius: Picture.corner(side, fit), style: .continuous))'* ]] || why+=("PictureGlass is clear Liquid Glass in the picture's own rounded square")
  print -r -- "$glass" | grep -qE 'stroke|Gradient|\.mask|eoFill|border' && why+=("no drawn edge line or rim on the glass")
  (( ${#why} )) && current=$(print -r -- "$current"; print -r -- "$shared	picture glass	every picture has one clear Liquid Glass layer over the image in its own rounded square and no edge line (owner, Dec 15: 'it's literally a glass effect over an image'; Dec 14: no edge line): ${(j:; :)why}")
fi
if [[ "$mode" == write ]]; then
  print -r -- "$current" > "$baseline"; exit 0
fi
new=$(comm -13 <(sort -u "$baseline") <(print -r -- "$current") | grep -v '^$')
if [[ -n "$new" ]]; then
  print -r -- "Every picture (album art, artist photos, profile pictures, initials) is a rounded square whose corner is a fixed share of its size, under one clear Liquid Glass layer and with no edge line, from one piece: ArtworkView, or .picture(side) / .picture(width:height:) and PictureFit (Core/Shared/Picture.swift, ArtworkView.swift). No circles, no hand corners or clips on a picture; a ring around one uses Picture.ring(around:padding:). Existing cases are in scripts/one-picture.baseline."
  print -r -- "$new"; exit 1
fi

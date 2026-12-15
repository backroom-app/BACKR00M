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
  plate=$(awk '/^struct PictureShadow/,/^}/' $shared)
  why=()
  grep -qE 'PictureEdge|PictureRim|PictureGlass' $shared && why+=("no PictureEdge, rim or PictureGlass")
  [[ $pic == *glassEffect* || $pic == *'.overlay'* ]] && why+=("nothing laid over the image and no glass on it")
  [[ $pic == *'.background { PictureShadow(side: side, fit: fit) }'* ]] || why+=(".picture(width:height:) puts PictureShadow behind the image")
  [[ $plate == *'side >= Design.Shared.pictureShadowFrom'* && $plate == *'.shadow(color: .black.opacity(Design.Shared.pictureShadowOpacity)'* ]] || why+=("PictureShadow is Chroma's soft plate under covers from Design.Shared.pictureShadowFrom up")
  print -r -- "$plate" | grep -qE 'stroke|Gradient|\.mask|eoFill|border|glassEffect' && why+=("no edge line, rim or glass on the plate")
  (( ${#why} )) && current=$(print -r -- "$current"; print -r -- "$shared	picture glass	pictures follow Chroma: no glass over or on the image (Chroma tried clear glass over a cover and found it smeared), a soft shadow plate under big covers, glass only as the surface a picture sits on (owner, Dec 15: 'how Chroma does it'; Dec 14: no edge line): ${(j:; :)why}")
fi
if [[ "$mode" == write ]]; then
  print -r -- "$current" > "$baseline"; exit 0
fi
new=$(comm -13 <(sort -u "$baseline") <(print -r -- "$current") | grep -v '^$')
if [[ -n "$new" ]]; then
  print -r -- "Every picture (album art, artist photos, profile pictures, initials) is a rounded square whose corner is a fixed share of its size, with no glass over it and no edge line, big covers on a soft shadow plate (Chroma's look), from one piece: ArtworkView, or .picture(side) / .picture(width:height:) and PictureFit (Core/Shared/Picture.swift, ArtworkView.swift). No circles, no hand corners or clips on a picture; a ring around one uses Picture.ring(around:padding:). Existing cases are in scripts/one-picture.baseline."
  print -r -- "$new"; exit 1
fi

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
  rim=$(awk '/^struct GlassRim: View/,/^}/' $shared)
  why=()
  grep -qE 'PictureEdge|PictureRim|PictureGlass|PictureShadow' $shared && why+=("no PictureEdge, PictureGlass or shadow plate")
  [[ $pic == *glassEffect* || $pic == *'.background'* ]] && why+=("no glass on the image itself and nothing behind it")
  [[ $pic == *'.overlay { GlassRim(corner: Picture.corner(side, fit), side: min(width, height)) }'* ]] || why+=(".picture(width:height:) lays GlassRim over the picture's edge, told the picture's side")
  [[ $rim == *'Picture.rim(side, base: Design.Shared.pictureGlassRim)'* && $rim == *'lineWidth: width)'* ]] || why+=("GlassRim's ring width comes from Picture.rim, so small art gets a thin rim or none (owner, Dec 16: far too thick on a playlist's row art)")
  [[ $rim == *'.strokeBorder(.white.opacity(Design.Shared.pictureGlassRimWhite), lineWidth: width)'* && $rim == *'.blur(radius: width / 2)'* && $rim == *'.clipShape(RoundedRectangle(cornerRadius: corner, style: .continuous))'* ]] || why+=("GlassRim is a soft white edge inside the picture (owner, Dec 16: the white glass edge seen on gradients, with no refraction or warping of the art): a white stroke at Design.Shared.pictureGlassRimWhite, blurred by half its width and kept inside the picture's rounded square")
  print -r -- "$rim" | grep -qE 'glassEffect|Gradient|shadow' && why+=("no glass on the rim (it lenses the art under it), no gradient and no shadow")
  (( ${#why} )) && current=$(print -r -- "$current"; print -r -- "$shared	picture glass	every picture is sharp with a soft white edge that never bends the art (owner, Dec 16): no glass over the image or on its rim, no shadow plate: ${(j:; :)why}")
fi
if [[ "$mode" == write ]]; then
  print -r -- "$current" > "$baseline"; exit 0
fi
new=$(comm -13 <(sort -u "$baseline") <(print -r -- "$current") | grep -v '^$')
if [[ -n "$new" ]]; then
  print -r -- "Every picture (album art, artist photos, profile pictures, initials) is a rounded square whose corner is a fixed share of its size, sharp under the stock Liquid Glass rim (GlassRim), with no glass over the whole image and no drawn line, from one piece: ArtworkView, or .picture(side) / .picture(width:height:) and PictureFit (Core/Shared/Picture.swift, ArtworkView.swift). No circles, no hand corners or clips on a picture; a ring around one uses Picture.ring(around:padding:). Existing cases are in scripts/one-picture.baseline."
  print -r -- "$new"; exit 1
fi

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
  [[ $pic == *glassEffect* || $pic == *'.background'* ]] && why+=("no SwiftUI glass on the image itself and nothing behind it")
  [[ $pic == *'.overlay { GlassRim(corner: Picture.corner(side, fit), side: min(width, height)) }'* ]] || why+=(".picture(width:height:) lays GlassRim over the picture's edge, told the picture's side")
  dock=$root/Views/Shared/DockGlass.swift
  [[ $rim == *'if Picture.rim(side, base: Design.Shared.pictureGlassRim) > 0'* ]] || why+=("GlassRim shows only where Picture.rim gives a rim, so small art gets none (owner, Dec 16: far too thick on a playlist's row art)")
  [[ $rim == *'DockGlass(corner: corner)'* ]] || why+=("GlassRim is DockGlass (Views/Shared/DockGlass.swift): Apple's clear glass lit by the Dock's own rim (owner, Dec 16: the rim comes from real glass lighting, like the macOS Dock)")
  print -r -- "$rim" | grep -qE 'stroke|glassEffect|Gradient|shadow|tint|blur|fill\(|opacity' && why+=("nothing drawn on the rim: no stroke, tint, gradient, blur, fill or shadow (owner, Dec 16: drawn strokes and tints look fake)")
  if [[ ! -f $dock ]] || ! grep -q 'UIGlassEffect(style: .clear)' $dock || ! grep -q 'filters.glassBackground' $dock || ! grep -q 'CASDFKeyFillHighlightEffect' $dock; then
    why+=("DockGlass is the Dock's glass: UIGlassEffect(style: .clear) with its glassBackground filter cleared of fog, lit by a CASDFKeyFillHighlightEffect rim")
  fi
  [[ -f $dock ]] && grep -q 'Refraction' $dock && why+=("DockGlass leaves the glass's edge refraction at stock (owner's Dock recipe, docs/design/DOCK-GLASS.md): no refraction override")
  (( ${#why} )) && current=$(print -r -- "$current"; print -r -- "$shared	picture glass	every picture is sharp under the Dock's glass rim (owner, Dec 16): DockGlass over its edge, nothing drawn, no shadow plate: ${(j:; :)why}")
fi
if [[ "$mode" == write ]]; then
  print -r -- "$current" > "$baseline"; exit 0
fi
new=$(comm -13 <(sort -u "$baseline") <(print -r -- "$current") | grep -v '^$')
if [[ -n "$new" ]]; then
  print -r -- "Every picture (album art, artist photos, profile pictures, initials) is a rounded square whose corner is a fixed share of its size, sharp under the Dock's glass rim (GlassRim over it is DockGlass: clear glass, no fog, lit top and bottom like the macOS Dock), with no drawn line, tint or plate, from one piece: ArtworkView, or .picture(side) / .picture(width:height:) and PictureFit (Core/Shared/Picture.swift, ArtworkView.swift). No circles, no hand corners or clips on a picture; a ring around one uses Picture.ring(around:padding:). Existing cases are in scripts/one-picture.baseline."
  print -r -- "$new"; exit 1
fi

#!/bin/zsh
cd "${AMR_GUARD_ROOT:-${0:A:h}/..}"
root=${1:-Backroom}
for f in Views/Library/LibraryHome.swift Views/Stats/RadioView.swift Views/Trackers/HomeExploreView.swift Views/Shared/StatsLook.swift Views/Album; do
  [[ -e $root/$f ]] || { print -r -- "tile-grid-one-path: $root/$f is gone; point this guard at the file that holds that code now."; exit 1 }
done
hits=$(grep -nE 'LazyVGrid\(|LazyHGrid\(' "$root/Views/Library/LibraryHome.swift" "$root/Views/Stats/RadioView.swift" "$root/Views/Trackers/HomeExploreView.swift" 2>/dev/null)
sized=$(grep -nE 'onGeometryChange' "$root/Views/Library/LibraryHome.swift" 2>/dev/null)
if [[ -n "$hits$sized" ]]; then
  print -r -- "Library, Stats and Trackers grids go through TileGridView / TileGrid.side (StatsLook.swift), sized from the screen: no own LazyVGrid, and no Library cell sized from a width it measures itself (that froze page swipes)."
  print -r -- "$hits$sized"; exit 1
fi
moving=$(grep -nE 'MarqueeText|FittedMarquee|badgeWidth' "$root/Views/Shared/StatsLook.swift" 2>/dev/null)
moving+=$(grep -rnE 'Marquee(Text)?\(text: *(album|playlist)\.' "$root/Views" 2>/dev/null)
if [[ -n "$moving" ]]; then
  print -r -- "Grid tile names never scroll: they run to the art's edge and truncate (TileLabel in StatsLook.swift), with no room held back for a badge that isn't showing."
  print -r -- "$moving"; exit 1
fi
dots=$(grep -nE 'truncationMode' "$root/Views/Shared/StatsLook.swift" 2>/dev/null)
if [[ -n "$dots" ]]; then
  print -r -- "Grid tile names never end in dots: long names fade out at the art's edge (TileLabel with TrailingFade)."
  print -r -- "$dots"; exit 1
fi
rails=$(grep -rnE 'Text\(related\.' "$root/Views/Album" --include='*.swift')
if [[ -n "$rails" ]]; then
  print -r -- "Album page cover rows (Featured On, More by) name covers with TileLabel: no dots, long names fade out at the cover's edge."
  print -r -- "$rails"; exit 1
fi
fades=$(grep -rnE 'LinearGradient\(colors: \[\.black, \.clear\], startPoint: \.leading' "$root/Views" --include='*.swift' 2>/dev/null | grep -vE '/(TrailingFade\.swift|MCUI/)')
if [[ -n "$fades" ]]; then
  print -r -- "The right-edge text fade is the shared TrailingFade (Views/Shared/TrailingFade.swift)."
  print -r -- "$fades"; exit 1
fi

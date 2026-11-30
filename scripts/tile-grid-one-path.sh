#!/bin/zsh
cd "${AMR_GUARD_ROOT:-${0:A:h}/..}"
root=${1:-AppleMusicReplica}
hits=$(grep -nE 'LazyVGrid\(|LazyHGrid\(' "$root/Views/LibraryHome.swift" "$root/Views/RadioView.swift" 2>/dev/null)
sized=$(grep -nE 'onGeometryChange' "$root/Views/LibraryHome.swift" 2>/dev/null)
if [[ -n "$hits$sized" ]]; then
  print -r -- "Library and Stats grids go through TileGridView / TileGrid.side (StatsLook.swift), sized from the screen: no own LazyVGrid, and no Library cell sized from a width it measures itself (that froze page swipes)."
  print -r -- "$hits$sized"; exit 1
fi
moving=$(grep -nE 'MarqueeText|FittedMarquee|badgeWidth' "$root/Views/StatsLook.swift" 2>/dev/null)
moving+=$(grep -rnE 'Marquee(Text)?\(text: *(album|playlist)\.' "$root/Views" 2>/dev/null)
if [[ -n "$moving" ]]; then
  print -r -- "Grid tile names never scroll: they run to the art's edge and truncate (TileLabel in StatsLook.swift), with no room held back for a badge that isn't showing."
  print -r -- "$moving"; exit 1
fi

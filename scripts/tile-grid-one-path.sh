#!/bin/zsh
cd "${AMR_GUARD_ROOT:-${0:A:h}/..}"
root=${1:-AppleMusicReplica}
hits=$(grep -nE 'LazyVGrid\(|LazyHGrid\(' "$root/Views/LibraryHome.swift" "$root/Views/RadioView.swift" 2>/dev/null)
sized=$(grep -nE 'onGeometryChange' "$root/Views/LibraryHome.swift" 2>/dev/null)
if [[ -n "$hits$sized" ]]; then
  print -r -- "Library and Stats grids go through TileGridView / TileGrid.side (StatsLook.swift), sized from the screen: no own LazyVGrid, and no Library cell sized from a width it measures itself (that froze page swipes)."
  print -r -- "$hits$sized"; exit 1
fi

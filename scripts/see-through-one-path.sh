#!/bin/sh
root="${1:-$(dirname "$0")/../Backroom}"
hits=$(grep -rn '\.blendMode(\.plusLighter)' "$root" --include='AlbumDetailView.swift' --include='AlbumDetailView+*.swift' --include='AlbumSongRow.swift' --include='AlbumDetailPieces.swift' --include='AlbumRowDownloads.swift' --include='AlbumDrawClock.swift' --include='AlbumLight.swift' --include='AlbumBackdrop.swift' --include='AlbumEditPieces.swift')
[ -z "$hits" ] || { echo "See-through album page text and icons use .seeThrough(color), not foregroundStyle + blendMode:"; echo "$hits"; exit 1; }
menu=$(grep -rl --include='AlbumDetailView.swift' --include='AlbumDetailView+*.swift' --include='AlbumSongRow.swift' --include='AlbumDetailPieces.swift' --include='AlbumRowDownloads.swift' --include='AlbumDrawClock.swift' --include='AlbumLight.swift' --include='AlbumBackdrop.swift' --include='AlbumEditPieces.swift' 'Menu {' "$root" | while read -r f; do
  awk -v f="$f" 'match($0, /^ *Menu \{/) {ind=RLENGTH-6} match($0, /^ *\} label: \{/) && RLENGTH-10==ind {l=NR; ind=-1; next} l && NF {if ($0 !~ /^ *(Label\(|Color\.clear)/) print f":"NR": "$0; l=0}' "$f"
done)
[ -z "$menu" ] || { echo "Album page menus show only a Label or a clear hit area as their label: a glyph drawn inside a Menu label loses the see-through album color, so draw it outside and lay the Menu over it, like rowMenuHost:"; echo "$menu"; exit 1; }

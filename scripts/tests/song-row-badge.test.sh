#!/bin/zsh
cd "${0:A:h}/../.."
. scripts/tests/lib/needs-swiftc.sh
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
out=$tmpdir/song-row-badge-test
part() { awk -v s="^struct $1[: ]" '$0 ~ s {on=1} on{print} on&&/^}/{exit}' "$2" }
{ print -r -- 'import SwiftUI'
  part LibrarySongRow Backroom/Views/Library/LibraryHome.swift
  part FittedMarquee Backroom/Views/Library/LibraryListsView.swift
  part MarqueeText Backroom/Views/NowPlaying/MarqueeText.swift
  part MarqueeWidthKey Backroom/Views/NowPlaying/MarqueeText.swift
} > "$tmpdir/Row.swift"
swiftc -parse-as-library -suppress-warnings -o "$out" "$tmpdir/Row.swift" Backroom/Views/Shared/TrailingFade.swift Backroom/Core/Shared/Design.swift scripts/tests/song-row-badge/main.swift 2>&1 || exit 1
"$out"

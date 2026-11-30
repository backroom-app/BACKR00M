#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
out=$tmpdir/song-row-badge-test
part() { awk -v s="^struct $1[: ]" '$0 ~ s {on=1} on{print} on&&/^}/{exit}' "$2" }
{ print -r -- 'import SwiftUI'
  part LibrarySongRow AppleMusicReplica/Views/Library/LibraryHome.swift
  part FittedMarquee AppleMusicReplica/Views/Library/LibraryListsView.swift
  part MarqueeText AppleMusicReplica/Views/NowPlaying/NowPlayingView.swift
  part MarqueeWidthKey AppleMusicReplica/Views/NowPlaying/NowPlayingView.swift
} > "$tmpdir/Row.swift"
swiftc -parse-as-library -suppress-warnings -o "$out" "$tmpdir/Row.swift" AppleMusicReplica/Views/Shared/TrailingFade.swift scripts/tests/song-row-badge/main.swift 2>&1 || exit 1
"$out"

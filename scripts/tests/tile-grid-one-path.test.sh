#!/bin/zsh
here=${0:A:h}
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT; mkdir -p "$tmpdir"/App/Views/{Library,Stats,Shared,Album,Trackers}
print -r -- 'TileGridView { Text("t") }' > "$tmpdir/App/Views/Trackers/HomeExploreView.swift"
print -r -- 'TileGridView { Text("a") }' > "$tmpdir/App/Views/Library/LibraryHome.swift"
print -r -- 'TileGridView { Text("b") }' > "$tmpdir/App/Views/Stats/RadioView.swift"
: > "$tmpdir/App/Views/Shared/StatsLook.swift"
AMR_GUARD_ROOT=$tmpdir "$here/../tile-grid-one-path.sh" App >/dev/null || { print "FAIL: shared grid flagged"; exit 1 }
print -r -- 'LazyVGrid(columns: cols) { }' > "$tmpdir/App/Views/Stats/RadioView.swift"
AMR_GUARD_ROOT=$tmpdir "$here/../tile-grid-one-path.sh" App >/dev/null && { print "FAIL: own grid not caught"; exit 1 }
print -r -- 'TileGridView { Text("b") }' > "$tmpdir/App/Views/Stats/RadioView.swift"
print -r -- 'LazyVGrid(columns: trackerColumns) { }' > "$tmpdir/App/Views/Trackers/HomeExploreView.swift"
AMR_GUARD_ROOT=$tmpdir "$here/../tile-grid-one-path.sh" App >/dev/null && { print "FAIL: Trackers own grid not caught: Trackers uses Library's TileGridView (owner, Dec 14)"; exit 1 }
print -r -- 'TileGridView { Text("t") }' > "$tmpdir/App/Views/Trackers/HomeExploreView.swift"
print -r -- '.onGeometryChange(for: CGFloat.self) { $0.size.width } action: { width = $0 }' > "$tmpdir/App/Views/Library/LibraryHome.swift"
AMR_GUARD_ROOT=$tmpdir "$here/../tile-grid-one-path.sh" App >/dev/null && { print "FAIL: self-measured width not caught"; exit 1 }
print -r -- 'TileGridView { Text("a") }' > "$tmpdir/App/Views/Library/LibraryHome.swift"
print -r -- 'MarqueeText(text: text, visibleWidth: side - badgeWidth)' > "$tmpdir/App/Views/Shared/StatsLook.swift"
AMR_GUARD_ROOT=$tmpdir "$here/../tile-grid-one-path.sh" App >/dev/null && { print "FAIL: scrolling grid tile not caught"; exit 1 }
print -r -- 'TileLabel(text: text)' > "$tmpdir/App/Views/Shared/StatsLook.swift"
print -r -- 'FittedMarquee(text: album.title, size: 13)' > "$tmpdir/App/Views/Library/LibraryListsView.swift"
AMR_GUARD_ROOT=$tmpdir "$here/../tile-grid-one-path.sh" App >/dev/null && { print "FAIL: scrolling album name not caught"; exit 1 }
rm -f "$tmpdir/App/Views/Library/LibraryListsView.swift"
AMR_GUARD_ROOT=$tmpdir "$here/../tile-grid-one-path.sh" App >/dev/null || { print "FAIL: truncating tile flagged"; exit 1 }
print -r -- 'Text(text).lineLimit(1).truncationMode(.tail)' > "$tmpdir/App/Views/Shared/StatsLook.swift"
AMR_GUARD_ROOT=$tmpdir "$here/../tile-grid-one-path.sh" App >/dev/null && { print "FAIL: dots on a grid tile not caught"; exit 1 }
print -r -- 'TileLabel(text: text)' > "$tmpdir/App/Views/Shared/StatsLook.swift"
print -r -- 'LinearGradient(colors: [.black, .clear], startPoint: .leading, endPoint: .trailing)' > "$tmpdir/App/Views/Other.swift"
AMR_GUARD_ROOT=$tmpdir "$here/../tile-grid-one-path.sh" App >/dev/null && { print "FAIL: own text fade not caught"; exit 1 }
mv "$tmpdir/App/Views/Other.swift" "$tmpdir/App/Views/Shared/TrailingFade.swift"
AMR_GUARD_ROOT=$tmpdir "$here/../tile-grid-one-path.sh" App >/dev/null || { print "FAIL: the shared fade flagged"; exit 1 }
print -r -- 'Text(related.title).lineLimit(1)' > "$tmpdir/App/Views/Album/AlbumDetailView.swift"
AMR_GUARD_ROOT=$tmpdir "$here/../tile-grid-one-path.sh" App >/dev/null && { print "FAIL: dotted album rail name not caught"; exit 1 }
print -r -- 'TileLabel(text: related.title, font: f, color: c)' > "$tmpdir/App/Views/Album/AlbumDetailView.swift"
AMR_GUARD_ROOT=$tmpdir "$here/../tile-grid-one-path.sh" App >/dev/null || { print "FAIL: shared rail label flagged"; exit 1 }
print -r -- 'Text(related.title).lineLimit(1)' > "$tmpdir/App/Views/Album/AlbumRails.swift"
AMR_GUARD_ROOT=$tmpdir "$here/../tile-grid-one-path.sh" App >/dev/null && { print "FAIL: dotted rail name outside AlbumDetailView not caught"; exit 1 }
rm -f "$tmpdir/App/Views/Album/AlbumRails.swift"
AMR_GUARD_ROOT=$tmpdir "$here/../tile-grid-one-path.sh" App >/dev/null || { print "FAIL: clean album folder flagged"; exit 1 }
rm -f "$tmpdir/App/Views/Shared/StatsLook.swift"
AMR_GUARD_ROOT=$tmpdir "$here/../tile-grid-one-path.sh" App >/dev/null && { print "FAIL: a missing guarded file passed"; exit 1 }
"$here/../tile-grid-one-path.sh" || { print "FAIL: the app's grid tiles"; exit 1 }
print "tile-grid-one-path: ok"

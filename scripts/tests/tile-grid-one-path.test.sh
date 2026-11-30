#!/bin/zsh
here=${0:A:h}
tmpdir=$(mktemp -d); mkdir -p "$tmpdir/App/Views"
print -r -- 'TileGridView { Text("a") }' > "$tmpdir/App/Views/LibraryHome.swift"
print -r -- 'TileGridView { Text("b") }' > "$tmpdir/App/Views/RadioView.swift"
AMR_GUARD_ROOT=$tmpdir "$here/../tile-grid-one-path.sh" App >/dev/null || { print "FAIL: shared grid flagged"; exit 1 }
print -r -- 'LazyVGrid(columns: cols) { }' > "$tmpdir/App/Views/RadioView.swift"
AMR_GUARD_ROOT=$tmpdir "$here/../tile-grid-one-path.sh" App >/dev/null && { print "FAIL: own grid not caught"; exit 1 }
print -r -- 'TileGridView { Text("b") }' > "$tmpdir/App/Views/RadioView.swift"
print -r -- '.onGeometryChange(for: CGFloat.self) { $0.size.width } action: { width = $0 }' > "$tmpdir/App/Views/LibraryHome.swift"
AMR_GUARD_ROOT=$tmpdir "$here/../tile-grid-one-path.sh" App >/dev/null && { print "FAIL: self-measured width not caught"; exit 1 }
print -r -- 'TileGridView { Text("a") }' > "$tmpdir/App/Views/LibraryHome.swift"
print -r -- 'MarqueeText(text: text, visibleWidth: side - badgeWidth)' > "$tmpdir/App/Views/StatsLook.swift"
AMR_GUARD_ROOT=$tmpdir "$here/../tile-grid-one-path.sh" App >/dev/null && { print "FAIL: scrolling grid tile not caught"; exit 1 }
print -r -- 'TileLabel(text: text)' > "$tmpdir/App/Views/StatsLook.swift"
print -r -- 'FittedMarquee(text: album.title, size: 13)' > "$tmpdir/App/Views/LibraryListsView.swift"
AMR_GUARD_ROOT=$tmpdir "$here/../tile-grid-one-path.sh" App >/dev/null && { print "FAIL: scrolling album name not caught"; exit 1 }
rm -f "$tmpdir/App/Views/LibraryListsView.swift"
AMR_GUARD_ROOT=$tmpdir "$here/../tile-grid-one-path.sh" App >/dev/null || { print "FAIL: truncating tile flagged"; exit 1 }
"$here/../tile-grid-one-path.sh" || { print "FAIL: the app's grid tiles"; exit 1 }
rm -rf "$tmpdir"; print "tile-grid-one-path: ok"

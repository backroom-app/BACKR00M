#!/bin/zsh
here=${0:A:h}
tmp=$(mktemp -d); mkdir -p "$tmp/App"
print -r -- 'Text("Library").font(.system(size: 34, weight: .bold))' > "$tmp/App/Bad.swift"
AMR_GUARD_ROOT=$tmp "$here/../one-sliding-title.sh" App >/dev/null && { print "FAIL: hand-made title not caught"; exit 1 }
print -r -- 'SlidingPageTitle(swipe: .library, title: "Library")' > "$tmp/App/Bad.swift"
AMR_GUARD_ROOT=$tmp "$here/../one-sliding-title.sh" App >/dev/null || { print "FAIL: shared title flagged"; exit 1 }
rm -rf "$tmp"; print "one-sliding-title: ok"

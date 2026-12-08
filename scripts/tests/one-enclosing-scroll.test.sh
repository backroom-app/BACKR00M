#!/bin/zsh
here=${0:A:h}
tmp=$(mktemp -d); mkdir -p "$tmp/App"
print -r -- 'while let v = c, !(v is UIScrollView) { c = v.superview }' > "$tmp/App/Bad.swift"
AMR_GUARD_ROOT=$tmp "$here/../one-enclosing-scroll.sh" App >/dev/null && { print "FAIL: hand-made walk not caught"; exit 1 }
print -r -- 'let s = view.enclosingScrollView' > "$tmp/App/Bad.swift"
AMR_GUARD_ROOT=$tmp "$here/../one-enclosing-scroll.sh" App >/dev/null || { print "FAIL: shared walk flagged"; exit 1 }
rm -rf "$tmp"; print "one-enclosing-scroll: ok"

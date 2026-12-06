#!/bin/zsh
here=${0:A:h}
tmp=$(mktemp -d)
mkdir -p "$tmp/App"
cat > "$tmp/App/Bad.swift" <<'SWIFT'
Text("x")
    .simultaneousGesture(
        DragGesture(minimumDistance: 0, coordinateSpace: .global)
            .onChanged { _ in }
    )
SWIFT
AMR_GUARD_ROOT=$tmp "$here/../np-no-touch-trackers.sh" App >/dev/null && { print "FAIL: tracker not caught"; exit 1 }
cat > "$tmp/App/Bad.swift" <<'SWIFT'
Text("x").simultaneousGesture(DragGesture(minimumDistance: 0).onChanged { _ in })
SWIFT
AMR_GUARD_ROOT=$tmp "$here/../np-no-touch-trackers.sh" App >/dev/null && { print "FAIL: one-line tracker not caught"; exit 1 }
cat > "$tmp/App/Bad.swift" <<'SWIFT'
Slider().gesture(DragGesture(minimumDistance: 0).onChanged { _ in })
SWIFT
AMR_GUARD_ROOT=$tmp "$here/../np-no-touch-trackers.sh" App >/dev/null || { print "FAIL: plain slider drag flagged"; exit 1 }
rm -rf "$tmp"
print "np-no-touch-trackers: ok"

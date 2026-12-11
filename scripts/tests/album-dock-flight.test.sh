#!/bin/zsh
cd "${0:A:h}/../.."
app_root=Backroom
detail=$app_root/Views/Album/AlbumDetailView.swift
pieces=$app_root/Views/Album/AlbumRowDownloads.swift
grep -q "flightHome" $detail && { print "the way back flies to where the wheel was when the flight started, not where it is now (flightHome)"; exit 1 }
flyer=$(sed -n '/^struct AlbumDockFlyer/,/^}/p' $pieces)
print -r -- "$flyer" | grep -q "Animatable" || { print "AlbumDockFlyer is not Animatable, so it can't follow the wheel while it flies"; exit 1 }
print -r -- "$flyer" | grep -q "glassEffect(" || { print "the flying wheel buttons lose their liquid glass"; exit 1 }
print -r -- "$flyer" | grep -q "controlBackground" && { print "the flying wheel buttons fade to a flat circle"; exit 1 }
flight=$(sed -n '/^struct AlbumDockFlight/,/^}/p' $pieces)
print -r -- "$flight" | grep -q "homeRow.rect" || { print "AlbumDockFlight doesn't read the wheel's live position"; exit 1 }
print -r -- "$flight" | grep -q "onAppear { fly(" || { print "the flight starts already landed: a layer added in the same update as its animated value never animates"; exit 1 }
sed -n '/private func updateWheelDock/,/^    }/p' $detail | grep -q "withAnimation" && { print "updateWheelDock animates the flight value while adding the layer, so nothing flies"; exit 1 }
sed -n '/^final class DockHomeRow/,/^}/p;/^@Observable/,+1p' $pieces | grep -q "@Observable" || { print "DockHomeRow isn't observed, so the flight can't follow the scroll"; exit 1 }
grep -q "AlbumDockFlight(homeRow:" $detail || { print "the album page doesn't fly its buttons through AlbumDockFlight"; exit 1 }
grep -q "ToolbarSpacer(" $detail || { print "the docked buttons share the Share pill instead of keeping their own glass"; exit 1 }
grep -q "sharedBackgroundVisibility(dockLanded" $detail || { print "the docked buttons' glass shows before they land"; exit 1 }
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
swiftc -o "$tmpdir/album-dock-flight" Backroom/Views/Album/AlbumDockPath.swift scripts/tests/album-dock-flight/main.swift 2>&1 || exit 1
"$tmpdir/album-dock-flight" || exit 1

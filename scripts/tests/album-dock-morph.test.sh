#!/bin/zsh
cd "${0:A:h}/../.."
app=Backroom
detail=$app/Views/Album/AlbumDetailView.swift
pieces=$app/Views/Album/AlbumRowDownloads.swift
flyer=$(sed -n '/^struct AlbumDockFlyer/,/^}/p' $pieces)
print -r -- "$flyer" | grep -q "AlbumDockPath.glass(" || { print "the flying glass keeps one shape instead of resizing from the pill to the top-bar circle"; exit 1 }
print -r -- "$flyer" | grep -q "clipShape(Capsule())" || { print "the pill's text spills outside the flying glass instead of being clipped inside it"; exit 1 }
print -r -- "$flyer" | grep -q "AlbumDockPath.labelShare(" || { print "the pill's text doesn't fade as the glass shrinks"; exit 1 }
print -r -- "$flyer" | grep -q "scaleEffect" && { print "the flying glass is scaled, which shrinks its glass edge and text instead of resizing the glass"; exit 1 }
flight=$(sed -n '/^struct AlbumDockFlight/,/^}/p' $pieces)
print -r -- "$flight" | grep -q "logicallyComplete" && { print "the flying glass is taken away while its spring is still moving, so the glass vanishes just before it settles"; exit 1 }
print -r -- "$flight" | grep -q "completionCriteria: .removed" || { print "the flight doesn't run its spring to the end before handing over to the top bar"; exit 1 }
grep -q "AlbumDockFlight(.*\.transition(.opacity)\|\.transition(.opacity)" <(sed -n '/private var flightLayer/,/^    }/p' $detail) || { print "the flying glass is cut away instead of crossfading with the top bar's own glass"; exit 1 }
sed -n '/private func flightSettled/,/^    }/p' $detail | grep -q "withAnimation" || { print "landing swaps the flying glass for the top bar's glass in one frame, so the glass blinks"; exit 1 }
row=$app/Views/Album/AlbumActionRow.swift
sed -n '/^struct WheelCart/,/^}/p' $row | grep -q "hidesSides" || { print "the wheel can't tell its side buttons are docked, so their glass stays behind in the wheel"; exit 1 }
sed -n '/^private struct WheelSlot/,/^}/p' $row | grep -q "if glass" || { print "the wheel draws a slot's glass even while its button is docked in the top bar"; exit 1 }
sed -n '/^struct ActionWheel/,/^}/p' $row | grep -q "glass: !(cart.hidesSides" || { print "the wheel doesn't drop the docked side buttons' glass"; exit 1 }
grep -q "hidesSides: flightLive" $detail || { print "the album page doesn't tell the wheel its side buttons are docked"; exit 1 }
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
swiftc -o "$tmpdir/album-dock-morph" $app/Views/Album/AlbumDockPath.swift scripts/tests/album-dock-morph/main.swift 2>&1 || exit 1
"$tmpdir/album-dock-morph"

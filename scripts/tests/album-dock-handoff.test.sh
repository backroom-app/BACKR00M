#!/bin/zsh
cd "${0:A:h}/../.."
app=$PWD/Backroom
detail=($app/Views/Album/AlbumDetailView*.swift)
fail=0
settled=$(sed -n '/func flightSettled/,/^    }/p' $detail)
print -r -- "$settled" | grep -q "withAnimation" && { print "FAIL landing fades dockLanded in with an animation, so the flying copy and the docked button show together for a moment: the handoff must be one instant swap"; fail=1 }
print -r -- "$settled" | grep -q "dockLanded = true" || { print "FAIL flightSettled no longer lands the dock"; fail=1 }
layer=$(sed -n '/var flightLayer/,/^    }/p' $detail)
print -r -- "$layer" | grep -q "transition" && { print "FAIL the flying copies fade out on landing while the docked buttons appear: a visible second step"; fail=1 }
print -r -- "$layer" | grep -q "!dockLanded" || { print "FAIL the flying copies stay up after the dock landed"; fail=1 }
sed -n '/var dockedWheelItems/,/^    }/p' $detail | grep -q "sharedBackgroundVisibility(dockLanded" || { print "FAIL the docked glass is not tied to landing"; fail=1 }
sed -n '/func docked</,/^    }/p' $detail | grep -q "hiddenUntil(dockLanded)" || { print "FAIL the docked content is not tied to landing"; fail=1 }
sed -n '/var headerTrailingMenu/,/^    }/p' $detail | grep -q "dockLanded" && { print "FAIL the Share and More group changes with landing: the toolbar items must not change after the buttons land"; fail=1 }
sed -n '/func updateWheelDock/,/^    }/p' $detail | grep -c "disablesAnimations" | grep -qx 2 || { print "FAIL docking or undocking animates the toolbar items in (the Share and More group and the glass pop in with the system zoom)"; fail=1 }
outside=$(sed -n '/func updateWheelDock/,/^    }/p' $detail | awk '/withTransaction\(swap\) \{/ { inside = 1; next } inside && /^            }/ { inside = 0; next } !inside && /(flight|flightLive|dockFace|dockLanded|wheelDocked) = / { print }')
[[ -n $outside ]] && { print -r -- "$outside"; print "FAIL the dock flips in more than one update: a dock value set outside the no-animation transaction draws the flight once with the old target, so it starts at its end and jumps (owner, Dec 16: the toolbar move stopped sliding)"; fail=1 }
[[ $fail -eq 0 ]] || exit 1
print "ok"

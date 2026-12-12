#!/bin/zsh
cd "${0:A:h}/../.."
fail=0
podium=$(awk '/^struct SocialRecapPodium/ {on=1} on {print} on && /^}/ {exit}' Backroom/Views/Social/SocialRecapReveal.swift)
[[ -n $podium ]] || { print "SocialRecapPodium is gone"; exit 1 }
[[ $podium == *'.shadow(color: medal'* ]] && { print "No glow behind the top artists on the recap (owner, Dec 12)"; fail=1 }
[[ $podium == *'foregroundStyle(SocialMedal.colors'* ]] && { print "No gold text on the recap's Top Artists page (owner, Dec 12)"; fail=1 }
tinted=$(grep -n 'foregroundStyle(recap.song.colors' Backroom/Views/Social/*.swift)
[[ -n $tinted ]] && { print "No yellow or album-colored text on the recap pages or the Inbox recap card (owner, Dec 12):"; print -r -- "$tinted"; fail=1 }
exit $fail

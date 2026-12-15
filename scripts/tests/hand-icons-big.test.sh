#!/bin/zsh
cd "${0:A:h}/../.."
app=Backroom
fail=0
[[ -d $app/Assets.xcassets/HandDrawnBig ]] && { print -r -- "FAIL big icons stay plain SF Symbols, so there are no calm copies (HandDrawnBig) in the app (owner, Dec 15)"; fail=1 }
grep -rlF 'HandDrawnBig' $app --include='*.swift' scripts/handdrawn/make-symbolsets.py 2>/dev/null | grep -q . && { print -r -- "FAIL nothing looks up or writes calm copies (HandDrawnBig): a big icon is the plain SF Symbol"; fail=1 }
grep -qE 'only=|"only" in style' scripts/handdrawn/make-symbolsets.py && { print -r -- "FAIL make-symbolsets.py picks icons by name for a style: no per-icon settings, every icon comes from the one rule (review K9)"; fail=1 }
asset=$(awk '/static func asset\(_ name: String, drawnAt size: CGFloat\)/ {on=1} on {print} on && /^    }$/ {exit}' $app/Views/Shared/HandIcons.swift)
print -r -- "$asset" | sed -n 2p | grep -qF 'guard HandIconSize.drawsHand(at: size) else { return nil }' || { print -r -- "FAIL an icon drawn at a size first asks HandIconSize.drawsHand(at:), so a big icon can never draw a hand-drawn copy"; fail=1 }
big=$(awk '/^struct BigIcon: View/ {on=1} on {print} on && /^}$/ {exit}' $app/Views/Shared/HandIcons.swift)
print -r -- "$big" | grep -qE '^ +Image\(icon: name, drawnAt: size\)$' || { print -r -- "FAIL BigIcon draws through Image(icon:drawnAt:) at its own size, so its size decides plain or hand-drawn"; fail=1 }
print -r -- "$big" | grep -qE '^ +\.font\(\.system\(size: size\)\)$' || { print -r -- "FAIL BigIcon sets the font from the same size it decides with"; fail=1 }
sizes=$(grep -rhoE 'BigIcon\(name: [^)]*size: [^)]*' $app --include='*.swift' | sed -E 's/.*size: //' | grep -oE 'Design\.[A-Za-z.]+' | sort -u)
[[ -n $sizes ]] || { print -r -- "FAIL no icon is drawn big through BigIcon"; fail=1 }
for s in ${(f)sizes}; do
  [[ $s == Design.NowPlaying.transport(Skip|Play|Pause)Font ]] || { print -r -- "FAIL BigIcon size $s is not one of the transport sizes HandIconSize.plainFrom is the smallest of, so it could draw a hand-drawn copy"; fail=1 }
done
row=$(awk '/func transportRow/ {on=1} on {print} on && /^    }$/ {exit}' $app/Views/NowPlaying/NowPlayingView+Transport.swift)
[[ $(print -r -- "$row" | grep -c 'BigIcon(name:') -eq 3 ]] || { print -r -- "FAIL Now Playing's back, play/pause and forward are drawn big through BigIcon"; fail=1 }
print -r -- "$row" | grep -qE 'drawnAt:|\.system\(size:[^)]*[0-9]' && { print -r -- "FAIL Now Playing's transport sizes come from Design.swift, once each (review K9)"; fail=1 }
[[ $fail -eq 0 ]] && print "hand-icons-big: ok"
exit $fail

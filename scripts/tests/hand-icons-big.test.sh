#!/bin/zsh
cd "${0:A:h}/../.."
app=Backroom
fail=0
plain=(${(f)"$(ls $app/Assets.xcassets/HandDrawnB | grep '\.symbolset$')"})
calm=(${(f)"$(ls $app/Assets.xcassets/HandDrawnBig 2>/dev/null | grep '\.symbolset$')"})
[[ ${(j:,:)plain} == ${(j:,:)calm} ]] || { print -r -- "FAIL every hand-drawn icon has a calm copy for big sizes (HandDrawnBig), so any icon drawn big wobbles less: ${#calm} of ${#plain}"; fail=1 }
grep -qE 'only=|"only" in style' scripts/handdrawn/make-symbolsets.py && { print -r -- "FAIL make-symbolsets.py picks icons by name for a style: no per-icon settings, every icon comes from the one rule (review K9)"; fail=1 }
names=$(grep -rhoE 'BigIcon\(name: [^,]*' $app --include='*.swift' | grep -oE '"[^"]+"' | tr -d '"' | sort -u | paste -sd, -)
[[ -n $names ]] || { print -r -- "FAIL no icon is drawn big through BigIcon"; fail=1 }
python3 scripts/tests/hand-icons-big/wobble.py scripts/handdrawn/outlines.json $app/Assets.xcassets $names scripts/handdrawn/make-symbolsets.py || fail=1
big=$(awk '/^struct BigIcon: View/ {on=1} on {print} on && /^}$/ {exit}' $app/Views/Shared/HandIcons.swift)
print -r -- "$big" | grep -qE '^ +Image\(icon: name, drawnAt: size\)$' || { print -r -- "FAIL BigIcon draws the icon through Image(icon:drawnAt:) at its own size, so a big icon gets the calm copy"; fail=1 }
print -r -- "$big" | grep -qE '^ +\.font\(\.system\(size: size\)\)$' || { print -r -- "FAIL BigIcon sets the font from the same size it picks the calm copy with"; fail=1 }
row=$(awk '/func transportRow/ {on=1} on {print} on && /^    }$/ {exit}' $app/Views/NowPlaying/NowPlayingView+Transport.swift)
[[ $(print -r -- "$row" | grep -c 'BigIcon(name:') -eq 3 ]] || { print -r -- "FAIL Now Playing's back, play/pause and forward are drawn big through BigIcon, which sets the font and picks the calm copy from one size"; fail=1 }
print -r -- "$row" | grep -qE 'drawnAt:|\.system\(size:[^)]*[0-9]' && { print -r -- "FAIL Now Playing's transport sizes come from Design.swift, once each (review K9)"; fail=1 }
[[ $fail -eq 0 ]] && print "hand-icons-big: ok"
exit $fail

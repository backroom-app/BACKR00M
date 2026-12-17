#!/bin/zsh
cd "${0:A:h}/../.."
app=Backroom
fail() { print -r -- "FAIL $1"; exit 1 }
settings=$app/Views/Settings/BackendSettingsView.swift
page=$(grep -F 'settingsPage("General"' $settings)
[[ -n $page ]] || fail "Settings has no General page"
first=$(print -r -- "$page" | sed -nE 's/.*settingsPage\("General"[^{]*\{ *([A-Za-z]+) *\}.*/\1/p')
[[ -n $first ]] || fail "the General page should show one list of titled sections (settingsPage(\"General\") { generalSections })"
body=$(awk -v name="$first" '$0 ~ "var " name "[: ]" {on=1} on {print} on && /^    }$/ {exit}' $settings)
[[ -n $body ]] || fail "can't find $first in BackendSettingsView.swift"
placed=$(print -r -- "$body" | awk '
  /Section *\(/ || /Section *\{/ { n++; if (match($0, /Section *\("[^"]+"/)) { s = substr($0, RSTART, RLENGTH); sub(/Section *\("/, "", s); sub(/"$/, "", s); name[n] = s } }
  /header: *\{/ { waiting = n }
  waiting && match($0, /Text\("[^"]+"\)/) { s = substr($0, RSTART + 6, RLENGTH - 8); name[waiting] = s; waiting = 0 }
  match($0, /(ColorPicker|Toggle|Picker|LabeledContent)\("[^"]+"/) { s = substr($0, RSTART, RLENGTH); sub(/^[A-Za-z]+\("/, "", s); sub(/"$/, "", s); row[++r] = s; in_[r] = n }
  END { for (i = 1; i <= r; i++) print name[in_[i]] "\t" row[i] }')
order=$(print -r -- "$placed" | cut -f1 | awk '!seen[$0]++' | paste -sd'|' -)
[[ $order == "Appearance|Playback|Lyrics|Downloads|History and Map|Privacy" ]] || fail "General's sections are '$order', not Appearance, Playback, Lyrics, Downloads, History and Map, Privacy"
[[ $(print -r -- "$placed" | head -1) == "Appearance"$'\t'"Accent Color" ]] || fail "Accent Color is not the first row of General: $(print -r -- "$placed" | head -1)"
expect=(
  "Appearance	Use animated album art as wallpaper"
  "Playback	Speed and Sleep Timer"
  "Playback	Play Clean Versions"
  "Playback	Clean Explicit Songs Ahead"
  "Lyrics	Lockscreen lyrics"
  "Lyrics	Translate Lyrics"
  "Lyrics	Romanize Lyrics"
  "Lyrics	Fetch lyrics for offline songs"
  "Downloads	Skip downloads for older track [v#] versions"
  "Downloads	Auto Download Library"
  "Downloads	Songs to preload"
  "Downloads	Only preload on Wi-Fi"
  "History and Map	Name Sessions by Place"
  "History and Map	Look Up Place Names with Apple"
  "History and Map	Keep a Listening Map"
  "History and Map	Map Colors"
  "Privacy	Network Activity"
)
for want in $expect; do
  print -r -- "$placed" | grep -qxF -- "$want" || fail "'${want#*	}' is not under ${want%%	*} in General"
done
grep -q '"Accent Color"' <(sed -n '/^enum SettingsSearch/,/^}/p' $settings) || fail "Settings search no longer finds Accent Color"
print "settings-general-order: ok"

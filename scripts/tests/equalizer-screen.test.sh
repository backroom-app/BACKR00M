#!/bin/zsh
cd "${0:A:h}/../.."
source scripts/tests/lib/probe-tree.sh
fail=0
app=$probe_root/Backroom
dir=$app/Views/Settings/Equalizer
settings=$app/Views/Settings/BackendSettingsView.swift
menu=$app/Views/NowPlaying/PlaybackMenuContent.swift
for f in $dir/EqualizerScreen.swift $dir/EqualizerCurve.swift $dir/EqualizerPresetsScreen.swift $dir/EqualizerMenu.swift; do
  [[ -f $f ]] || { print -r -- "FAIL: $f is missing (Settings › Equalizer)"; exit 1 }
done
grep -q 'NavigationLink { EqualizerScreen() }' $settings || { print -r -- "FAIL: Settings opens the Equalizer page by pushing it (NavigationLink { EqualizerScreen() })"; fail=1 }
grep -q '"Equalizer": \[' $settings || { print -r -- "FAIL: Settings search finds the Equalizer page (SettingsSearch.pages)"; fail=1 }
grep -q 'children: \[info, EqualizerMenu.menu()\]' $menu || { print -r -- "FAIL: Now Playing's ••• menu has the Equalizer submenu next to Track Info"; fail=1 }
writes=$(grep -n 'eq\.state\.[A-Za-z.]* *=[^=]\|equalizer\.state\.[A-Za-z.]* *=[^=]' $dir/*.swift $settings)
[[ -z $writes ]] || { print -r -- "FAIL: the screens change the equalizer only through Equalizer.update:"; print -r -- "$writes"; fail=1 }
grep -q 'onDisappear { eq.compare(false) }' $dir/EqualizerScreen.swift || { print -r -- "FAIL: leaving the Equalizer page ends a comparison, so the EQ never stays off by itself"; fail=1 }
grep -q 'eq.importText(text)' $dir/EqualizerPresetsScreen.swift || { print -r -- "FAIL: profiles are imported through Equalizer.importText (EQPresetText)"; fail=1 }
grep -q 'FilePicker.present(' $dir/EqualizerPresetsScreen.swift || { print -r -- "FAIL: profile files are picked through FilePicker"; fail=1 }
curve=$(cat $dir/EqualizerCurve.swift)
[[ $curve == *'EQResponse.curve('* && $curve == *'EQCurveScale.dragged('* && $curve == *'EQCurveScale.pinched('* ]] || { print -r -- "FAIL: the curve is drawn from EQResponse and dragged and pinched through EQCurveScale (Core)"; fail=1 }
[[ $curve != *'minimumDistance: 0'* ]] || { print -r -- "FAIL: the curve's dots use no touch-down drag (it would hold the finger from scrolling)"; fail=1 }
grep -q 'case Equalizer$\|enum Equalizer {' $app/Core/Shared/Design.swift || { print -r -- "FAIL: the Equalizer's sizes live in Design.Equalizer"; fail=1 }
exit $fail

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
grep -q 'PageLink { EqualizerScreen() }' $settings || { print -r -- "FAIL: Settings opens the Equalizer page by pushing it (PageLink { EqualizerScreen() }), locked or not"; fail=1 }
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
unlock=$dir/EqualizerUnlock.swift
[[ -f $unlock ]] || { print -r -- "FAIL: $unlock holds the locked equalizer's ask (Equalizer.change, .unlockToEdit())"; fail=1 }
if [[ -f $unlock ]]; then
  grep -q 'UnlockSheet.show(.feature(.equalizer))' $unlock || { print -r -- "FAIL: a locked edit opens the plans sheet (UnlockSheet.show(.feature(.equalizer)))"; fail=1 }
  grep -q 'guard !update(change) else { return }' $unlock || { print -r -- "FAIL: Equalizer.change asks for the plans only when update refuses"; fail=1 }
  grep -q 'allowsHitTesting(unlocked)' $unlock && grep -q 'onTapGesture { EqualizerUnlock.ask() }' $unlock || { print -r -- "FAIL: a locked control takes no edits and a tap on it opens the plans once (not every slider step)"; fail=1 }
fi
direct=$(grep -n '\.update {\|\.update(' $dir/*.swift $app/Views/NowPlaying/PlaybackMenuContent.swift | grep -v "^$unlock:")
[[ -z $direct ]] || { print -r -- "FAIL: the screens and menus change the EQ through eq.change, which asks for the plans while locked:"; print -r -- "$direct"; fail=1 }
screen=$(cat $dir/EqualizerScreen.swift)
n=$(grep -c '\.unlockToEdit()' $dir/EqualizerScreen.swift)
(( n >= 7 )) || { print -r -- "FAIL: every control on the Equalizer page (switch, curve, compare, mode, bands, add band, level, save) carries .unlockToEdit(), found $n"; fail=1 }
[[ $screen == *'ObservedObject private var plan = Lantern.Plan.shared'* ]] || { print -r -- "FAIL: the page redraws when the plan changes (it observes Lantern.Plan.shared)"; fail=1 }
rows=$(awk '/^struct EqualizerBandRows/ {on=1} on {print}' $dir/EqualizerScreen.swift)
[[ $rows == *'EQSlider.moved(band, knob, to: position)'* && $rows == *'EQSlider.position(band, knob)'* ]] || { print -r -- "FAIL: a band's sliders move on EQSlider's scale, the curve dots' scale"; fail=1 }
for knob in '"Frequency", .frequency' '"Gain", .gain' '"Q", .q'; do
  [[ $rows == *"slider($knob"* ]] || { print -r -- "FAIL: the band has a slider for $knob with its live value"; fail=1 }
done
[[ $rows != *'TextField'* || $rows == *'EQSlider.typed('* ]] || { print -r -- "FAIL: a band value is typed only after a tap on its label, read by EQSlider.typed"; fail=1 }
[[ $rows != *'log('* && $rows != *'exp('* ]] || { print -r -- "FAIL: the band rows hand-roll a log scale instead of EQSlider"; fail=1 }
grep -q 'guard EqualizerUnlock.unlocked else { return EqualizerUnlock.ask() }' $dir/EqualizerPresetsScreen.swift || { print -r -- "FAIL: importing a profile while locked opens the plans"; fail=1 }
exit $fail

#!/bin/zsh
cd "${0:A:h}/../.."
source scripts/tests/lib/probe-tree.sh
fail=0
app=$probe_root/Backroom
eq=$app/Backend/Playback/Equalizer.swift
dir=$app/Views/Settings/Equalizer
[[ -f $eq && -f $dir/EqualizerScreen.swift ]] || { print -r -- "FAIL: the equalizer is missing"; exit 1 }
access=$(awk '/^enum EqualizerAccess/ {on=1} on {print} on && /^}/ {exit}' $eq)
[[ $access == *'#if DEBUG'*'LanternAsk.allows(debug: true) { Lantern.allows(.extras) }'*'#else'*'LanternAsk.allows(debug: false) { Lantern.allows(.extras) }'* ]] || { print -r -- "FAIL: the EQ is Pro (owner, Dec 16): EqualizerAccess.allowed reads the Lantern pass in Release and stays unlocked in Debug, like Clean Song"; fail=1 }
[[ $access != *'free'* ]] || { print -r -- "FAIL: the EQ is no longer free (owner, Dec 16): no free switch"; fail=1 }
grep -q 'EqualizerTap.source.set(EQAccess.plays(state, unlocked: unlocked, comparing: comparing))' $eq || { print -r -- "FAIL: the plan sent to the tap comes from EQAccess.plays, so a lapsed plan bypasses with the settings kept"; fail=1 }
edit=$(awk '/    func edit\(/ {on=1} on {print} on && /^    }$/ {exit}' $eq)
[[ $edit == *'EQAccess.edits(unlocked: unlocked)'*'UnlockSheet.show(.feature)'* ]] || { print -r -- "FAIL: a locked edit opens the Plans sheet (Equalizer.edit, UnlockSheet.show(.feature))"; fail=1 }
grep -q 'private func update(' $eq || { print -r -- "FAIL: Equalizer.update is private, so every screen change goes through the gated edit"; fail=1 }
imports=$(awk '/func importText\(/ {on=1} on {print} on && /^    }$/ {exit}' $eq)
[[ $imports == *'EQAccess.edits(unlocked: unlocked)'* ]] || { print -r -- "FAIL: AutoEQ import is behind the same check"; fail=1 }
attach=$(awk '/func attach\(/ {on=1} on {print} on && /^    }$/ {exit}' $eq)
[[ $attach == *'send()'* ]] || { print -r -- "FAIL: every new song sends the plan again, so a plan that lapsed since turns the EQ off"; fail=1 }
used=$(grep -n 'eq\.update\|Equalizer\.shared\.update\|equalizer\.update' $dir/*.swift $app/Views/Settings/BackendSettingsView.swift $app/Views/NowPlaying/PlaybackMenuContent.swift)
[[ -z $used ]] || { print -r -- "FAIL: screens change the EQ only through the gated Equalizer.edit:"; print -r -- "$used"; fail=1 }
screen=$(cat $dir/EqualizerScreen.swift)
[[ $screen == *'.lockedTap(!eq.unlocked)'* && $screen == *'rows.lockedTap(locked)'* && $screen == *'UnlockSheet.show(.feature)'* ]] || { print -r -- "FAIL: free users see the page and curve, and a tap on a locked control opens the Plans sheet once (lockedTap), never one sheet per slider move"; fail=1 }
presets=$(cat $dir/EqualizerPresetsScreen.swift)
[[ $presets == *'guard eq.unlocked else'*'UnlockSheet.show(.feature)'* ]] || { print -r -- "FAIL: importing a profile while locked opens the Plans sheet"; fail=1 }
rows=$(awk '/^struct EqualizerBandRows/ {on=1} on {print} on && /^}/ {exit}' $dir/EqualizerScreen.swift)
for label in '"Frequency"' '"Gain"' '"Width"'; do
  [[ $rows == *"LabeledContent($label, value:"*'Slider('* ]] || { print -r -- "FAIL: each band's $label is a slider with its live value beside it (owner, Dec 16)"; fail=1 }
done
[[ $rows == *'EQCurveScale.x(band.frequency)'* ]] || { print -r -- "FAIL: the frequency slider is on the curve's log scale"; fail=1 }
[[ $rows != *'TextField'* ]] || { print -r -- "FAIL: band values are set with sliders, not typed (owner, Dec 16)"; fail=1 }
exit $fail

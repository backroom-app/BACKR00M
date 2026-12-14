#!/bin/zsh
cd "${0:A:h}/../.."
app=$PWD/Backroom
fail=0
mod=$app/Backend/Settings/ModSettings.swift
if ! grep -q '@Published var speedAndSleep: Bool' $mod || ! grep -qE 'speedAndSleep = defaults\.object\(forKey: Key\.speedAndSleep\) as\? Bool \?\? false$' $mod; then
  print -r -- "FAIL Speed and Sleep Timer have their own setting, off by default (ModSettings.speedAndSleep, saved in settings.json) (owner, Dec 14)"
  fail=1
fi
if ! awk '/static func children\(\) -> \[UIMenuElement\]/,/^    }/' Backroom/Views/NowPlaying/PlaybackMenuContent.swift | grep -q 'guard ModSettings.shared.speedAndSleep else { return \[\] }'; then
  print -r -- "FAIL Now Playing's ••• menu shows the Speed and Sleep sliders only while the setting is on (SliderMenuBuilder.children)"
  fail=1
fi
if ! grep -q 'Toggle("Speed and Sleep Timer", isOn: \$mod.speedAndSleep)' Backroom/Views/Settings/BackendSettingsView.swift; then
  print -r -- "FAIL Settings has a Speed and Sleep Timer switch in a SettingRow"
  fail=1
fi
exit $fail

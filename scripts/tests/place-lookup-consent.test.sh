#!/bin/zsh
cd "${0:A:h}/../.."
app=$PWD/Backroom
fail=0
mod=$app/Backend/Settings/ModSettings.swift
grep -qF 'placeLookup = defaults.object(forKey: Key.placeLookup) as? Bool ?? false' $mod \
  || { print -r -- "FAIL Apple place-name lookups are off until the user agrees (ModSettings.placeLookup, default off; owner, Dec 14)"; fail=1 }
opened=$(awk '/func statsOpened\(\) -> Bool \{/,/^    }$/' $mod)
[[ $opened == *'statsOpens += 1'* && $opened == *'PlaceLookup.asks(statsOpens: statsOpens, answered: placeLookupAnswered)'* ]] \
  || { print -r -- "FAIL each Stats open is counted in saved settings and PlaceLookup.asks decides whether this open asks (the second, once)"; fail=1 }
stats=$app/Views/Stats/RadioView.swift
grep -qF '.onReceive(AppRouter.shared.$tab.removeDuplicates()) { tab in if tab == .radio, mod.statsOpened() { askingPlaceLookup = true } }' $stats \
  || { print -r -- "FAIL opening the Stats tab counts the open and shows the consent prompt when PlaceLookup says so"; fail=1 }
grep -qF '.alert("Send your location to Apple for more accurate place names?", isPresented: $askingPlaceLookup)' $stats \
  || { print -r -- "FAIL the consent prompt asks in plain words: Send your location to Apple for more accurate place names?"; fail=1 }
grep -qF 'Button("Allow") { mod.answerPlaceLookup(true) }' $stats && grep -qF 'Button("Don'"'"'t Allow", role: .cancel) { mod.answerPlaceLookup(false) }' $stats \
  || { print -r -- "FAIL the consent prompt has Allow and Don't Allow, each saved as the answer"; fail=1 }
grep -A1 -F 'Toggle("Look Up Place Names with Apple", isOn: $mod.placeLookup)' Backroom/Views/Settings/BackendSettingsView.swift | grep -qF 'settingDescription(' \
  || { print -r -- "FAIL Settings has a switch for Apple place-name lookups with its description (SettingRow)"; fail=1 }
exit $fail

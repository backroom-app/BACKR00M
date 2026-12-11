#!/bin/zsh
cd "${0:A:h}/../.."
app=Backroom
settings=$app/Views/Settings/BackendSettingsView.swift
fail=0
for opener in $app/Views/Library/LibraryView.swift $app/Views/Stats/RadioView.swift; do
  if grep -q 'navigationDestination(isPresented: $showSettings)' $opener && ! grep -q 'sheet(isPresented: $showSettings)' $opener; then
    print -r -- "ok   ${opener:t} pushes Settings full screen onto its own stack"
  else
    print -r -- "FAIL ${opener:t} opens Settings as a sheet: push it with .navigationDestination(isPresented: \$showSettings), so it slides in full screen with the back arrow"
    fail=1
  fi
done
sheets=$(grep -rn -B2 -A1 'BackendSettingsView()' $app --include='*.swift' | grep -E '\.sheet\(|fittedSheetHeights|fullScreenCover|HostedSheet|FittedSheet')
if [[ -n $sheets ]]; then
  print -r -- "FAIL Settings is still shown in a sheet, where the fitted height measures its long list and resizes the sheet while it measures:"
  print -r -- "$sheets"
  fail=1
else
  print -r -- "ok   Settings is never put in a sheet"
fi
if grep -q 'NavigationStack' $settings; then
  print -r -- "FAIL BackendSettingsView builds its own NavigationStack: a pushed page uses the stack it is pushed on"
  fail=1
else
  print -r -- "ok   Settings uses the opener's stack"
fi
if grep -q 'floatingUniversalButton("Import Audio"' $settings && ! grep -q 'floatingSheetButton' $settings; then
  print -r -- "ok   Import Audio floats above the music bar on the Settings page"
else
  print -r -- "FAIL Import Audio is still placed as a sheet's button: use floatingUniversalButton, which sits above the music bar"
  fail=1
fi
exit $fail

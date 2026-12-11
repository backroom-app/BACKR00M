#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
out=$tmpdir/floating-circle-test
swiftc -D DEBUG -o "$out" Backroom/Views/Library/HomePage.swift Backroom/Views/Shared/FavoriteSymbol.swift scripts/tests/floating-circle/main.swift 2>&1 || exit 1
failed=0
"$out" || failed=1
app=Backroom
if [[ -e $app/Views/Library/FloatingCircle.swift ]] || grep -rqE 'floatingMorphButton|FloatingMorph|HomeCircle' $app --include='*.swift'; then
  print "FAIL the bottom-right circle (star, bell, Import Audio pill) is still there: Favorites is a star in Library's top bar"
  failed=1
else
  print "ok   no bottom-right circle"
fi
bells=$(grep -rnE '"bell(\.[a-z.]+)?"' $app --include='*.swift' | grep -v '/MCUI/')
if [[ -n $bells ]]; then
  print "FAIL a bell is drawn; the Inbox opens by pulling down on Social or tapping the Library tab on Social:"
  print -r -- "$bells"
  failed=1
else
  print "ok   no bell anywhere"
fi
if grep -qE 'embedded|importing: Binding' $app/Views/Settings/BackendSettingsView.swift; then
  print "FAIL Settings is still built as a swipe page (embedded): it is only the page Library's gear pushes"
  failed=1
else
  print "ok   Settings is only the gear's page, which keeps Import Audio"
fi
if grep -q 'floatingUniversalButton("Import Audio"' $app/Views/Settings/BackendSettingsView.swift; then
  print "ok   Import Audio stays reachable from the gear's Settings page"
else
  print "FAIL Import Audio has no place once the circle is gone: keep it as the Settings page's floating button"
  failed=1
fi
if grep -q 'router.select(' $app/App/ContentView.swift && grep -q 'tappedAgain.send' $app/Views/Onboarding/Tour.swift && grep -q 'HomePage.tapAgain' $app/Views/Library/LibraryView.swift; then
  print "ok   tapping the Library tab again opens Search on Library and the Inbox on Social"
else
  print "FAIL tapping the Library tab again does nothing: send it to the Library (AppRouter.tappedAgain) and act on HomePage.tapAgain"
  failed=1
fi
exit $failed

#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
app=$PWD/Backroom
h=$app/Backend/History
fail=0
finder=$h/SessionPlaceFinder.swift
mod=$app/Backend/Settings/ModSettings.swift
grep -qF 'static let byPlace = "AMRModNameByPlace"' $mod || { print -r -- "FAIL there is no Name Sessions by Place setting"; fail=1 }
grep -qF 'sessionPlaces = defaults.bool(forKey: Key.byPlace)' $mod || { print -r -- "FAIL Name Sessions by Place is not off until it is turned on"; fail=1 }
grep -A1 -F 'Toggle("Name Sessions by Place", isOn: $mod.sessionPlaces)' $app/Views/Settings/BackendSettingsView.swift | grep -qF 'settingDescription(' \
  || { print -r -- "FAIL Settings has no Name Sessions by Place switch with its description"; fail=1 }
grep -qF '<key>NSLocationWhenInUseUsageDescription</key>' $PWD/Info.plist || { print -r -- "FAIL the app does not say why it asks for location"; fail=1 }
[[ -f $finder ]] || { print -r -- "FAIL there is no SessionPlaceFinder"; exit 1 }
grep -qF 'requestLocation()' $finder || { print -r -- "FAIL session places are not one location fix each"; fail=1 }
grep -qE 'startUpdatingLocation|startMonitoringSignificantLocationChanges|requestAlwaysAuthorization|allowsBackgroundLocationUpdates' $finder && { print -r -- "FAIL session places follow the phone instead of taking one fix while the app is open"; fail=1 }
grep -qF 'requestWhenInUseAuthorization()' $finder || { print -r -- "FAIL turning the switch on does not ask for location while using the app"; fail=1 }
grep -qF 'applicationState == .active' $finder || { print -r -- "FAIL a place fix is taken while the app is closed"; fail=1 }
grep -qF 'ModSettings.shared.sessionPlaces' $finder || { print -r -- "FAIL place fixes are taken with the switch off"; fail=1 }
grep -qF 'PlaceNames.nearest(' $finder || { print -r -- "FAIL place names do not come from the list kept in the app"; fail=1 }
grep -rlE 'CLGeocoder|MKReverseGeocodingRequest|MKLocalSearch|MKMapItemRequest|reverseGeocode' $app --include='*.swift' | grep -q . && { print -r -- "FAIL a location is sent off the phone to be named"; fail=1 }
grep -qF 'SessionPlaceFinder.shared.find(' $h/SessionRecorder.swift || { print -r -- "FAIL sessions never ask for their place"; fail=1 }
grep -qF 'SessionCalendar.title(header, places: mod.sessionPlaces)' $app/Views/History/HistoryPieces.swift || { print -r -- "FAIL the session list ignores the place switch"; fail=1 }
grep -qF 'SessionCalendar.title($0, places: mod.sessionPlaces)' $app/Views/History/SessionDetailView.swift || { print -r -- "FAIL the session page title ignores the place switch"; fail=1 }
grep -qF 'places: mod.sessionPlaces' $app/Views/History/HistoryView.swift || { print -r -- "FAIL the Resumed from lines ignore the place switch"; fail=1 }
out=$tmpdir/session-places-test
if ! swiftc -swift-version 6 -o "$out" $h/HistoryModels.swift $h/ListeningSession.swift $h/OperationText.swift $h/HistoryText.swift \
  $h/SessionListing.swift $h/PlaceNames.swift scripts/tests/session-places/main.swift >$tmpdir/build.log 2>&1; then
  print -r -- "FAIL the session places test does not build:"; grep -m5 'error:' $tmpdir/build.log; exit 1
fi
SWIFT_BACKTRACE=enable=no "$out" $app/Resources/PlaceNames.tsv || fail=1
exit $fail

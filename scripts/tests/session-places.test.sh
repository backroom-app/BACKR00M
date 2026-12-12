#!/bin/zsh
cd "${0:A:h}/../.."
app=$PWD/Backroom
h=$app/Backend/History
fail=0
finder=$h/SessionPlaceFinder.swift
mod=$app/Backend/Settings/ModSettings.swift
grep -qF 'static let byPlace = "AMRModNameByPlace"' $mod || { print -r -- "FAIL there is no Name Sessions by Place setting"; fail=1 }
grep -qF 'sessionPlaces = defaults.object(forKey: Key.byPlace) as? Bool ?? true' $mod || { print -r -- "FAIL Name Sessions by Place is on until it is turned off (owner, Dec 12)"; fail=1 }
grep -qF 'perform(steps.find(end: end, for: id' $finder || { print -r -- "FAIL sessions do not take their ask and fix steps from SessionPlaceSteps (Core, SessionPlaceStepsTests: the first session asks, owner Dec 12)"; fail=1 }
grep -A1 -F 'Toggle("Name Sessions by Place", isOn: $mod.sessionPlaces)' $app/Views/Settings/BackendSettingsView.swift | grep -qF 'settingDescription(' \
  || { print -r -- "FAIL Settings has no Name Sessions by Place switch with its description"; fail=1 }
grep -qF '<key>NSLocationWhenInUseUsageDescription</key>' $PWD/Info.plist || { print -r -- "FAIL the app does not say why it asks for location"; fail=1 }
[[ -f $finder ]] || { print -r -- "FAIL there is no SessionPlaceFinder"; exit 1 }
grep -qF 'requestLocation()' $finder || { print -r -- "FAIL session places are not one location fix each"; fail=1 }
grep -qE 'startUpdatingLocation|startMonitoringSignificantLocationChanges|requestAlwaysAuthorization|allowsBackgroundLocationUpdates' $finder && { print -r -- "FAIL session places follow the phone instead of taking one fix while the app is open"; fail=1 }
grep -qF 'requestWhenInUseAuthorization()' $finder || { print -r -- "FAIL turning the switch on does not ask for location while using the app"; fail=1 }
grep -qF 'applicationState == .active' $finder || { print -r -- "FAIL a place fix is taken while the app is closed"; fail=1 }
grep -qF 'ModSettings.shared.sessionPlaces' $finder || { print -r -- "FAIL place fixes are taken with the switch off"; fail=1 }
grep -qF 'steps.failed(domain: domain, code: code, on: ModSettings.shared.sessionPlaces, open: UIApplication.shared.applicationState == .active)' $finder || { print -r -- "FAIL a passing location error asks again without telling the steps whether the switch is on and the app is open (review B3)"; fail=1 }
awk '/didFailWithError/ {on=1} on {print} on && /^    }/ {exit}' $finder | tr -d ' \n' | grep -qF 'letraw=errorasNSErrorletdomain=raw.domainletcode=raw.code' || { print -r -- "FAIL the location error reaches the steps as something other than its own domain and code (SessionPlaceSteps decides which errors pass)"; fail=1 }
grep -qE 'CLError|locationUnknown' $finder && { print -r -- "FAIL SessionPlaceFinder decides which location errors pass; SessionPlaceSteps.Failure.of(domain:code:) does (review c, guards-6)"; fail=1 }
grep -A1 -F '.onChange(of: mod.sessionPlaces)' $app/Views/Settings/BackendSettingsView.swift | grep -qF 'else { SessionPlaceFinder.shared.turnedOff() }' || { print -r -- "FAIL turning Name Sessions by Place off does not tell the finder (SessionPlaceFinder.turnedOff), so sessions keep waiting for a place"; fail=1 }
awk '/func turnedOff\(\)/ {on=1} on {print} on && /^    }/ {exit}' $finder | grep -qF 'steps.turnedOff()' || { print -r -- "FAIL SessionPlaceFinder.turnedOff does not forget the waiting sessions (steps.turnedOff)"; fail=1 }
grep -qF 'PlaceNames.nearest(' $finder || { print -r -- "FAIL place names do not come from the list kept in the app"; fail=1 }
grep -rlE 'CLGeocoder|MKReverseGeocodingRequest|MKLocalSearch|MKMapItemRequest|reverseGeocode' $app --include='*.swift' | grep -q . && { print -r -- "FAIL a location is sent off the phone to be named"; fail=1 }
grep -qF 'SessionPlaceFinder.shared.find(' $h/SessionRecorder.swift || { print -r -- "FAIL sessions never ask for their place"; fail=1 }
grep -qF 'places: mod.sessionPlaces' $app/Views/History/HistorySessionPlays.swift || { print -r -- "FAIL the session list ignores the place switch"; fail=1 }
grep -qF 'SessionCalendar.title($0, places: mod.sessionPlaces)' $app/Views/History/SessionDetailView.swift || { print -r -- "FAIL the session page title ignores the place switch"; fail=1 }
exit $fail

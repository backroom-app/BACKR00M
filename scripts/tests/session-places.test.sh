#!/bin/zsh
cd "${0:A:h}/../.."
app=$PWD/Backroom
h=$app/Backend/History
fail=0
finder=$h/SessionPlaceFinder.swift
mod=$app/Backend/Settings/ModSettings.swift
grep -qF 'static let byPlace = "AMRModNameByPlace"' $mod || { print -r -- "FAIL there is no Name Sessions by Place setting"; fail=1 }
grep -qF 'sessionPlaces = defaults.object(forKey: Key.byPlace) as? Bool ?? true' $mod || { print -r -- "FAIL Name Sessions by Place is on until it is turned off (owner, Dec 12)"; fail=1 }
grep -qF 'run.find(end: end, for: id, at: Date(), device: self)' $finder || { print -r -- "FAIL sessions do not take their ask and fix steps from SessionPlaceRun (Core, SessionPlaceRunTests and SessionPlaceStepsTests: the first session asks, owner Dec 12)"; fail=1 }
find_call=$(awk 'index($0, "    func find(end: Bool, for id: UUID) {") == 1 { on = 1 } on { print } on && /^    }$/ { exit }' $finder)
[[ $find_call == '    func find(end: Bool, for id: UUID) {
        run.find(end: end, for: id, at: Date(), device: self)
    }' ]] || { print -r -- "FAIL SessionPlaceFinder.find hands SessionPlaceRun.find itself as the device, so Core reads the switch and whether the app is open and decides that no location ask starts with the switch off or the app off screen (review M4)"; fail=1 }
while IFS='|' read -r line why; do
  (( $(grep -cxF -- "$line" $finder) == 1 )) || { print -r -- "FAIL SessionPlaceFinder does not have, once and as it is, '${line#"${line%%[! ]*}"}': $why (SessionPlaceRunTests hold what Core does with it; review N5)"; fail=1 }
done <<'LINES'
    var locationAccess: SessionPlaceSteps.Access { Self.access(manager.authorizationStatus) }|the steps read the phone's location permission as it is now
    var placesOn: Bool { ModSettings.shared.sessionPlaces }|the steps read the Name Sessions by Place switch
    var open: Bool { UIApplication.shared.applicationState == .active }|the steps read whether the app is open
    func askAccess() { manager.requestWhenInUseAuthorization() }|the ask step asks for location while using the app
    func requestFix() { manager.requestLocation() }|the locate step takes one location fix
    func stopFixes() { manager.stopUpdatingLocation() }|the stop step cancels the location ask (review c, L5)
LINES
off_call=$(awk 'index($0, "    func turnPlacesOff(notice: Bool) {") == 1 { on = 1 } on { print } on && /^    }$/ { exit }' $finder)
[[ $off_call == '    func turnPlacesOff(notice: Bool) {
        ModSettings.shared.sessionPlaces = false
        if notice { Toast.show("Allow Location for Backroom in the Settings app to name sessions by place.") }
    }' ]] || { print -r -- "FAIL SessionPlaceFinder.turnPlacesOff does not turn the switch off, with the Settings app notice only when Core asks for it"; fail=1 }
grep -A1 -F 'Toggle("Name Sessions by Place", isOn: $mod.sessionPlaces)' $app/Views/Settings/BackendSettingsView.swift | grep -qF 'settingDescription(' \
  || { print -r -- "FAIL Settings has no Name Sessions by Place switch with its description"; fail=1 }
grep -qF '<key>NSLocationWhenInUseUsageDescription</key>' $PWD/Info.plist || { print -r -- "FAIL the app does not say why it asks for location"; fail=1 }
[[ -f $finder ]] || { print -r -- "FAIL there is no SessionPlaceFinder"; exit 1 }
grep -qF 'requestLocation()' $finder || { print -r -- "FAIL session places are not one location fix each"; fail=1 }
grep -qE 'startUpdatingLocation|startMonitoringSignificantLocationChanges|requestAlwaysAuthorization|allowsBackgroundLocationUpdates' $finder && { print -r -- "FAIL session places follow the phone instead of taking one fix while the app is open"; fail=1 }
grep -qF 'requestWhenInUseAuthorization()' $finder || { print -r -- "FAIL turning the switch on does not ask for location while using the app"; fail=1 }
grep -qF 'applicationState == .active' $finder || { print -r -- "FAIL a place fix is taken while the app is closed"; fail=1 }
grep -qF 'ModSettings.shared.sessionPlaces' $finder || { print -r -- "FAIL place fixes are taken with the switch off"; fail=1 }
grep -qF 'self.run.failed(domain: domain, code: code, device: self)' $finder || { print -r -- "FAIL a passing location error asks again without the steps reading whether the switch is on and the app is open (review B3)"; fail=1 }
grep -qF 'self.run.answered(Self.access(status), device: self)' $finder || { print -r -- "FAIL a location permission answer does not reach SessionPlaceRun with the finder as the device"; fail=1 }
awk '/didFailWithError/ {on=1} on {print} on && /^    }/ {exit}' $finder | tr -d ' \n' | grep -qF 'letraw=errorasNSErrorletdomain=raw.domainletcode=raw.code' || { print -r -- "FAIL the location error reaches the steps as something other than its own domain and code (SessionPlaceSteps decides which errors pass)"; fail=1 }
grep -qE 'CLError|locationUnknown' $finder && { print -r -- "FAIL SessionPlaceFinder decides which location errors pass; SessionPlaceSteps.Failure.of(domain:code:) does (review c, guards-6)"; fail=1 }
wiring=$(python3 - $app/Views/Settings/BackendSettingsView.swift $finder $app <<'EOF'
import pathlib, re, sys
view, finder, app = (pathlib.Path(a) for a in sys.argv[1:4])
v = view.read_text().split("\n")
toggle = [n for n, l in enumerate(v) if 'Toggle("Name Sessions by Place", isOn: $mod.sessionPlaces)' in l]
call = [n for n, l in enumerate(v) if l.strip() == ".onChange(of: mod.sessionPlaces) { _, on in SessionPlaceFinder.shared.switched(on) }"]
if len(toggle) != 1 or len(call) != 1 or not 0 < call[0] - toggle[0] <= 4:
    print("the Name Sessions by Place switch does not hand its new value, as it is, to SessionPlaceFinder.switched right under the switch (SessionPlaceSteps.switched decides what on and off do)")
callers = sum(p.read_text().count("SessionPlaceFinder.shared.switched(") for p in app.rglob("*.swift"))
if callers != 1:
    print("SessionPlaceFinder.switched is called %d times; only the switch hands it its value" % callers)
f = finder.read_text()
body = re.search(r"func switched\(_ on: Bool\) \{\n(.*?)\n    \}", f, re.S)
if not body or body.group(1).strip() != "run.switched(on, device: self)":
    print("SessionPlaceFinder.switched does not hand the switch's value to SessionPlaceRun.switched")
if re.search(r"SessionPlaceSteps\(\)|\bsteps\.|switch step|case \.(ask|locate|stop|refuseLoudly|turnOffQuietly)\b", f):
    print("SessionPlaceFinder keeps its own steps or maps a step to a call itself; SessionPlaceRun does (Core, SessionPlaceRunTests)")
EOF
)
[[ -z $wiring ]] || { print -r -- "FAIL $wiring"; fail=1 }
grep -qF 'PlaceNames.nearest(' $finder || { print -r -- "FAIL place names do not come from the list kept in the app"; fail=1 }
store=$h/PlaceLookupStore.swift
grep -rlE 'CLGeocoder|MKReverseGeocodingRequest|MKLocalSearch\b|MKLocalSearch\.|MKMapItemRequest|reverseGeocode' $app --include='*.swift' | grep -vxF $store | grep -q . && { print -r -- "FAIL a location is sent off the phone to be named somewhere other than PlaceLookupStore (the one Apple lookup, behind the user's consent)"; fail=1 }
lookup=$(awk '/    func name\(latitude: Double, longitude: Double\) async -> String\? \{/,/^    }$/' $store 2>/dev/null)
first=$(print -r -- "$lookup" | sed -n 2p | sed 's/^ *//')
[[ $first == 'guard ModSettings.shared.placeLookup else { return nil }' ]] || { print -r -- "FAIL PlaceLookupStore.name checks the user's consent (ModSettings.placeLookup) before anything else, so nothing is sent while it is off (owner, Dec 14)"; fail=1 }
print -r -- "$lookup" | grep -qF 'Self.geocode(' || { print -r -- "FAIL PlaceLookupStore.name does not look the place up with Apple when allowed"; fail=1 }
grep -qF 'PlaceLookup.key(latitude: latitude, longitude: longitude)' $store 2>/dev/null || { print -r -- "FAIL looked-up names are not kept per rounded coordinate (PlaceLookup.key)"; fail=1 }
grep -qE 'SavedFile<\[String: String\]>\("Place Names.json"' $store 2>/dev/null || { print -r -- "FAIL looked-up names are not saved (SavedFile Place Names.json)"; fail=1 }
grep -qF 'PlaceLookup.name(geocoded: geocoded, bundled: bundled, allowed: ModSettings.shared.placeLookup)' $finder || { print -r -- "FAIL a session's name is not picked by PlaceLookup.name (Apple's name while allowed, else the bundled town)"; fail=1 }
grep -qF 'SessionPlaceFinder.shared.find(' $h/SessionRecorder.swift || { print -r -- "FAIL sessions never ask for their place"; fail=1 }
grep -n 'sessionPlaces' $h/SessionRecorder.swift | grep -q . && { print -r -- "FAIL SessionRecorder reads the place switch before asking for a place: SessionPlaceSteps.find, through the finder, is the one place the switch is decided (review N5b)"; fail=1 }
grep -qF 'places: mod.sessionPlaces' $app/Views/History/HistorySessionPlays.swift || { print -r -- "FAIL the session list ignores the place switch"; fail=1 }
grep -qF 'navigationTitle(header.map { HistoryText.day($0.startedAt) }' $app/Views/History/SessionDetailView.swift || { print -r -- "FAIL the session page is not titled by its date (owner, Dec 14)"; fail=1 }
grep -qF 'if mod.sessionPlaces, let place = SessionCalendar.place(header)' $app/Views/History/SessionDetailView.swift || { print -r -- "FAIL the session page ignores the place switch (its place line)"; fail=1 }
exit $fail

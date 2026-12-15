#!/bin/zsh
cd "${0:A:h}/../.."
app=$PWD/Backroom
fail=0
view=$app/Views/History/HistoryMapView.swift
pieces=$app/Views/History/HistoryMapPieces.swift
recorder=$app/Backend/History/TrailRecorder.swift
store=$app/Backend/History/TrailStore.swift
stats=$app/Views/Stats/RadioView.swift
settings=$app/Views/Settings/BackendSettingsView.swift
mod=$app/Backend/Settings/ModSettings.swift
for f in $view $pieces $recorder $store; do
  [[ -f $f ]] || { print -r -- "FAIL ${f:t} is missing: the History map has no screen, trail or recorder"; fail=1 }
done
(( fail )) && exit 1
toolbar=$(awk '/^private struct StatsToolbar/ {on=1} on {print} on && /^}$/ {exit}' $stats)
[[ $toolbar == *'TopBarButton(systemName: "location.fill", label: "Map", action: openMap)'* ]] || { print -r -- "FAIL Stats' top bar has no Map button (owner, Dec 14: a toolbar map button)"; fail=1 }
grep -qF 'HistoryMapView()' $stats || { print -r -- "FAIL the Map button does not open the map"; fail=1 }
grep -qF '.toolbar(.hidden, for: .tabBar)' $view || { print -r -- "FAIL the map is not full screen (the tab bar stays)"; fail=1 }
grep -qF '.fullScreenCover' $view && { print -r -- "FAIL the map opens as a new fullScreenCover (pushed instead, like Settings)"; fail=1 }
grep -qF 'MapPolyline(coordinates: stroke.coordinates)' $view || { print -r -- "FAIL the map draws no path"; fail=1 }
grep -qF 'PlayHistory.shared.mapDays(points, in: scrub.cut(whole), by: mod.mapColorBy)' $view || { print -r -- "FAIL the map's days, gaps and colors do not come from MapDays (through PlayHistory.mapDays) cut by the range bar, colored by the Map Colors setting"; fail=1 }
grep -qF 'span.interval(now: Date(),' $view || { print -r -- "FAIL the range bar does not end right now (MapSpan.interval)"; fail=1 }
grep -qF '@State private var span = MapSpan.standard' $view || { print -r -- "FAIL the map does not open on the past month (MapSpan.standard)"; fail=1 }
grep -qF 'Palette.trail(TrailColor.of(average: average, key: top.name))' $view || { print -r -- "FAIL path colors do not come from TrailColor (never beige, white or black)"; fail=1 }
grep -qF 'AlbumBackdropBlur.load(url)' $view || { print -r -- "FAIL path colors are not the album page's blurred backdrop"; fail=1 }
grep -qF 'MapBubble.declutter(places)' $pieces && grep -qF 'MapBubble.place(path)' $pieces || { print -r -- "FAIL art bubbles are not placed by MapBubble"; fail=1 }
grep -qF 'PictureCard(look: .mapBubble)' $pieces || { print -r -- "FAIL the art bubble is not a picture card (PictureCardLook.mapBubble)"; fail=1 }
grep -qF '.glassEffect(.regular, in: RoundedRectangle(cornerRadius: Design.Map.barCorner, style: .continuous))' $pieces || { print -r -- "FAIL the range bar is not floating glass"; fail=1 }
grep -qF 'scrub.drag(which, to:' $pieces || { print -r -- "FAIL the range bar's ends do not undraw the path through MapScrub"; fail=1 }
for span in month year all; do
  grep -qE "\\.$span: \"[a-z.]+\"" $pieces || { print -r -- "FAIL the range menu has no icon for .$span"; fail=1 }
done
grep -qF 'filter.take($0)' $recorder || { print -r -- "FAIL location fixes are kept without TrailFilter (vague, made-up and impossible VPN-style places)"; fail=1 }
grep -qF 'let wanted = playing && ModSettings.shared.mapTrail && allowed' $recorder || { print -r -- "FAIL the trail is recorded while nothing plays or with Keep a Listening Map off"; fail=1 }
grep -qF 'manager.stopUpdatingLocation()' $recorder || { print -r -- "FAIL location updates never stop when the music stops"; fail=1 }
grep -qE 'CLGeocoder|reverseGeocode|URLSession|requestAlwaysAuthorization' $recorder $store $view $pieces && { print -r -- "FAIL the map sends the trail off the phone or asks for Always location"; fail=1 }
grep -qF 'TrailRecorder.shared.heard(playing: player.isPlaying)' $app/Backend/History/SessionRecorder.swift || { print -r -- "FAIL the recorder is not told when music plays and stops"; fail=1 }
grep -qF 'SavedFolder<[TrailPoint]>' $store || { print -r -- "FAIL the trail is not saved through SavedFolder"; fail=1 }
grep -qF 'mapTrail = defaults.object(forKey: Key.mapTrail) as? Bool ?? true' $mod || { print -r -- "FAIL Keep a Listening Map has no saved setting"; fail=1 }
grep -qF 'mapColorBy = (defaults.string(forKey: Key.mapColorBy)).flatMap(MapColorBy.init(rawValue:)) ?? .artist' $mod || { print -r -- "FAIL Map Colors does not default to artist (owner, Dec 14)"; fail=1 }
grep -A1 -F 'Toggle("Keep a Listening Map", isOn: $mod.mapTrail)' $settings | grep -qF 'settingDescription(' || { print -r -- "FAIL Settings has no Keep a Listening Map switch with its description"; fail=1 }
grep -qF 'Picker("Map Colors", selection: $mod.mapColorBy)' $settings || { print -r -- "FAIL Settings has no Map Colors choice (artist or album; owner, Dec 14: settings live in Settings)"; fail=1 }
grep -rlF 'mapColorBy = ' $app/Views --include='*.swift' | grep -q . && { print -r -- "FAIL Map Colors is changed outside Settings"; fail=1 }
exit $fail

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
grep -qF '.pageDestination(isPresented: $showMap)' $stats || { print -r -- "FAIL the map is not full screen (the tab bar stays)"; fail=1 }
grep -qF '.fullScreenCover' $view && { print -r -- "FAIL the map opens as a new fullScreenCover (pushed instead, like Settings)"; fail=1 }
bar=$(awk '/barAccessory|safeAreaInset\(edge: \.bottom\)/ {on=1} on {print} on && /^        }$/ {exit}' $view)
[[ $bar == *'.barAccessory(holds: true) {'*'HistoryMapBar('* && $bar != *'.padding('* ]] || { print -r -- "FAIL the map's floating panel is not on the music bar's lane (owner, Dec 16: always the music bar's width, moving with it): wrap HistoryMapBar in .barAccessory(holds: true) with no padding of its own"; fail=1 }
packs=$app/Backend/History/RoadPacks.swift
grep -qF 'request.setValue("Backroom/\(version) (+https://joinbackroom.app; support@joinbackroom.app)", forHTTPHeaderField: "User-Agent")' $packs || { print -r -- "FAIL speed limit downloads do not name the app, its version and a contact (Overpass asks clients to identify themselves; a generic User-Agent gets 406 or a ban; unproven as the phone's cause, Dec 16)"; fail=1 }
grep -qF 'static let mostAsked = 8' $app/Core/History/RoadLimits.swift && grep -qF '== .overpass }.prefix(RoadTile.mostAsked)' $packs || { print -r -- "FAIL one speed limit download asks Overpass for more than 8 tiles (the interim polite limit until our own packs, Dec 16)"; fail=1 }
grep -qF 'MapPolyline(coordinates: stroke.coordinates)' $view || { print -r -- "FAIL the map draws no path"; fail=1 }
grep -qF 'let cut = scrub.cut(whole)' $view && grep -qF 'PlayHistory.shared.mapDays(points, in: cut, by: mod.mapColorBy)' $view || { print -r -- "FAIL the map's days, gaps and colors do not come from MapDays (through PlayHistory.mapDays) cut by the range bar, colored by the Map Colors setting"; fail=1 }
grep -qF 'span.interval(now: Date(),' $view || { print -r -- "FAIL the range bar does not end right now (MapSpan.interval)"; fail=1 }
grep -qF '@State private var span = MapSpan.standard' $view || { print -r -- "FAIL the map does not open on the past month (MapSpan.standard)"; fail=1 }
grep -qF 'Palette.trail(TrailColor.of(average: average, key: top.name))' $view || { print -r -- "FAIL path colors do not come from TrailColor (never beige, white or black)"; fail=1 }
grep -qF 'AlbumBackdropBlur.load(url)' $view || { print -r -- "FAIL path colors are not the album page's blurred backdrop"; fail=1 }
grep -qF 'MapBubble.declutter(places)' $pieces && grep -qF 'MapBubble.place(path)' $pieces || { print -r -- "FAIL art bubbles are not placed by MapBubble"; fail=1 }
grep -qF 'PictureCard(look: .mapBubble)' $pieces || { print -r -- "FAIL the art bubble is not a picture card (PictureCardLook.mapBubble)"; fail=1 }
grep -qF '.glassEffect(.regular.interactive(), in: RoundedRectangle(cornerRadius: Design.Map.barCorner, style: .continuous))' $pieces || { print -r -- "FAIL the map's floating panel is not touch-reactive glass (owner, Dec 16: glass in maps doesn't react to touch; the panel holds the range menu, the Speeding switch and the knob)"; fail=1 }
grep -qF '.glassEffect(.regular, in: RoundedRectangle(cornerRadius: Design.Map.barCorner' $pieces && { print -r -- "FAIL the map's floating panel still has plain glass"; fail=1 }
grep -qF '.glassEffect(.regular, in: MapBubbleArrow())' $pieces && grep -qF '.glassEffect(.regular, in: RoundedRectangle(cornerRadius: Design.Corner.card, style: .continuous))' $pieces || { print -r -- "FAIL the bubble arrow and the speeding callout take no touch, so their glass stays plain"; fail=1 }
grep -qF 'set: { scrub.drag(.start, to: Double($0)) }' $pieces && grep -qF 'ProgressBarView(progress:' $pieces || { print -r -- "FAIL the map's time slider is not Now Playing's ProgressBarView (owner, Dec 16: reused, one knob) setting how far back the path shows through MapScrub"; fail=1 }
grep -qE 'struct (ProgressBar|Scrub|Knob)[A-Za-z]*' $pieces $view && { print -r -- "FAIL the map draws its own slider instead of reusing ProgressBarView"; fail=1 }
for span in month year all; do
  grep -qE "\\.$span: \"[a-z.]+\"" $pieces || { print -r -- "FAIL the range menu has no icon for .$span"; fail=1 }
done
grep -qF 'filter.take($0)' $recorder || { print -r -- "FAIL location fixes are kept without TrailFilter (vague, made-up and impossible VPN-style places)"; fail=1 }

grep -qF 'manager.stopUpdatingLocation()' $recorder || { print -r -- "FAIL location updates never stop when the music stops"; fail=1 }
grep -qE 'CLGeocoder|reverseGeocode|URLSession|requestAlwaysAuthorization' $recorder $store $view $pieces && { print -r -- "FAIL the map sends the trail off the phone or asks for Always location"; fail=1 }
grep -qF 'TrailRecorder.shared.heard(playing: player.isPlaying)' $app/Backend/History/SessionRecorder.swift || { print -r -- "FAIL the recorder is not told when music plays and stops"; fail=1 }
grep -qF 'SavedFolder<[TrailPoint]>' $store || { print -r -- "FAIL the trail is not saved through SavedFolder"; fail=1 }
grep -qF 'mapTrail = defaults.object(forKey: Key.mapTrail) as? Bool ?? true' $mod || { print -r -- "FAIL Keep a Listening Map has no saved setting"; fail=1 }
grep -qF 'mapColorBy = (defaults.string(forKey: Key.mapColorBy)).flatMap(MapColorBy.init(rawValue:)) ?? .artist' $mod || { print -r -- "FAIL Map Colors does not default to artist (owner, Dec 14)"; fail=1 }
grep -A1 -F 'Toggle("Keep a Listening Map", isOn: $mod.mapTrail)' $settings | grep -qF 'settingDescription(' || { print -r -- "FAIL Settings has no Keep a Listening Map switch with its description"; fail=1 }
grep -qF 'Picker("Map Colors", selection: $mod.mapColorBy)' $settings || { print -r -- "FAIL Settings has no Map Colors choice (artist or album; owner, Dec 14: settings live in Settings)"; fail=1 }
grep -rlF 'mapColorBy = ' $app/Views --include='*.swift' | grep -q . && { print -r -- "FAIL Map Colors is changed outside Settings"; fail=1 }
packs=$app/Backend/History/RoadPacks.swift
[[ -f $packs ]] || { print -r -- "FAIL RoadPacks.swift is missing: no speed limits for the map (owner's Listening Map mockup)"; exit 1 }
grep -qF 'location.speedAccuracy >= 0 && location.speedAccuracy < TrailRecorder.speedSlack ? location.speed : -1' $recorder || { print -r -- "FAIL the trail keeps no speed, or keeps a speed the phone is unsure of"; fail=1 }
grep -A3 -F '<key>UIBackgroundModes</key>' $PWD/Info.plist | grep -qF '<string>location</string>' && { print -r -- "FAIL the location background mode is on: iOS shows the blue navigation pill while you only listen (owner, Dec 16)"; fail=1 }
grep -qE 'CLBackgroundActivitySession|allowsBackgroundLocationUpdates|showsBackgroundLocationIndicator' $recorder && { print -r -- "FAIL the trail keeps location running in the background, which shows iOS's blue pill (owner, Dec 16)"; fail=1 }
grep -qF 'let wanted = playing && open && ModSettings.shared.mapTrail && allowed' $recorder || { print -r -- "FAIL the trail records while the app is closed (it must record only while music plays with the app open; owner, Dec 16)"; fail=1 }
grep -qF 'if mod.mapTilesAllowed { showMap = true } else { askingMapTiles = true }' $stats && grep -qF '.alert("Maps Load from Apple", isPresented: $askingMapTiles)' $stats || { print -r -- "FAIL the map opens without asking once before Apple map pictures load (owner OK, Dec 15)"; fail=1 }
grep -qF 'static let host = "overpass-api.de"' $packs && grep -qF 'URL(string: "https://\(Self.host)/api/interpreter")' $packs || { print -r -- "FAIL speed limits come from somewhere other than the public Overpass server (no own hosting)"; fail=1 }
grep -qF 'guard onCellular || NetworkPath.mayPreload(wifiOnly: true) else { return }' $packs || { print -r -- "FAIL speed limits download by themselves on cellular or in Low Data Mode"; fail=1 }
grep -qF 'let recent = points.filter { month.contains($0.at) }' $view || { print -r -- "FAIL the map does not fetch the past month's speed limits by itself (Wi-Fi only)"; fail=1 }
grep -qF 'Button { downloadShownArea() } label: {' $view && grep -qF 'Label("Download Speed Limits Here", menuIcon: DownloadMenuSymbol.name)' $view || { print -r -- "FAIL there is no way to download a region's speed limits ahead"; fail=1 }
grep -qF 'NetworkActivity.shared.record(host: host, purpose: Self.purpose, requests: use.requests, bytes: use.bytes,' $packs && grep -qF 'sent[RoadPack.host, default: (0, 0)].requests += 1' $packs && grep -qF 'sent[Self.host, default: (0, 0)].requests += 1' $packs || { print -r -- "FAIL speed limit downloads are not counted in Network Activity, per server (our packs and Overpass)"; fail=1 }
grep -qF 'NetworkActivity.shared.record(host: "Apple", purpose: NetworkLedger.placeNames)' $app/Backend/History/PlaceLookupStore.swift || { print -r -- "FAIL Apple place lookups are not counted in Network Activity"; fail=1 }
grep -qF 'HistoryMapSpeedingCallout(mark: worst, miles: Self.miles)' $view && grep -qF 'Text(Speeding.text(mark, miles: miles))' $pieces || { print -r -- "FAIL the map has no \"82 in a 55\" callout (owner's mockup)"; fail=1 }
grep -qF 'Toggle("Speeding", isOn: $speeding)' $pieces || { print -r -- "FAIL the range bar has no Speeding switch (owner's mockup)"; fail=1 }
grep -qF 'Text(RoadPacks.credit)' $pieces || { print -r -- "FAIL speed limits are shown without the OpenStreetMap credit"; fail=1 }
grep -qF 'NetworkActivityView()' $settings || { print -r -- "FAIL Settings has no Network Activity line (owner: requests per host and size)"; fail=1 }
grep -qF 'HistoryMapSpeedTicks(ticks: ticks, proxy: proxy, camera: camera)' $view || { print -r -- "FAIL speeding is not short red ticks beside the path (owner's mockup)"; fail=1 }
grep -qF '.onTapGesture { location in pick(near: location, proxy: proxy) }' $view || { print -r -- "FAIL tapping a speeding stretch does not call it out (owner's mockup)"; fail=1 }
grep -qF 'Text("Your route and listening never leave your phone. This is everything the map sent, and where.")' $pieces || { print -r -- "FAIL Network Activity does not open with the mockup's line"; fail=1 }
grep -qF 'Text(NetworkLedger.title(visit))' $pieces || { print -r -- "FAIL recent requests are not titled like the mockup (Looked up 3 place names, Downloaded speed limits near ...)"; fail=1 }
grep -qF 'title: town.map { "Downloaded speed limits near \($0)" } ?? "Downloaded speed limits")' $packs || { print -r -- "FAIL a speed limit download is not one line in Network Activity"; fail=1 }
grep -qF 'Task { await packs.download(RoadTile.covering(recent), onCellular: false) }' $view || { print -r -- "FAIL speed limits stop downloading when the map closes (owner: in the background)"; fail=1 }
exit $fail

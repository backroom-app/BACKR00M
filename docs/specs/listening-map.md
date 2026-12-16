# Listening Map (spec, Dec 14)

Owner's idea, not built yet. One writer builds it, test-first, on its own branch from the trusted head.

## Opening it
- A map icon in the toolbar opens a full-screen map with floating Liquid Glass controls.
- Its top bar: Back, the title, and a "..." menu (not a gear: the gear is only for Settings on the 5 main tabs' top screens). The "..." menu holds:
  - "Colour paths by Artist / Album" (a visual choice, so it lives here).
  - "Network activity": a plain log of everything the map sent off the phone. For example: "Backroom sent 1 request to Cloudflare: downloaded Florida speed limits (12 MB), Dec 14", or "Backroom sent 23 requests to Apple for place names this month". Counts per destination, newest first.
- Speeding marks are turned on and off only by the switch on the timeline panel.
- Speed-limit packs are managed automatically in the background (download, refresh, cleanup); the Network activity log is how the user sees them.

## The path
- The path is everywhere you went, from the phone's own location (CoreLocation). A VPN doesn't affect it.
- Each day is one segment of the path.
- A segment's colour is the album page's background blur colour of that day's top artist or album.
  - A new setting chooses Artist or Album; Artist is the default.
  - Colourless art (mostly white, black or beige): use the strongest colour in the art; if there's none, the next most-played artist's colour. Never draw a white, beige or black path.
- Art on the path: the top artist's or album's art floats in Liquid Glass at the middle of the day's segment. It sits at the horizontal or vertical centre, whichever way the segment runs more, with a small gap so it hugs the path.
  - It scales with zoom, and fades when there isn't room.

## Timeline
- A floating glass bar at the bottom. Scrubbing it draws the path forward or back from the start or the end.
- The range is the past month by default. An arrow picker above it (like Stats' range picker) switches to past year or all time. Not a paid feature.
- The timeline's right end is now (live): the path keeps drawing as you move.
- No music playing: the path still draws from GPS, as a thin grey dashed line ("no music"). It is never filled with the last thing you played, whether the gap is an hour or a month.
- Overlapping paths: the days being scrubbed to are drawn on top, so a one-off trip stands out from routine routes.

## Speeding marks (the timeline switch, off by default)
- Speed comes from GPS (CLLocation.speed), sampled while you move.
- Speed limit: Apple gives apps no speed limits. Maximum privacy: never send a road or position.
  - When speeding marks are turned on, ask once to download the state's speed-limit pack ("Download Florida's speed limits, about N MB?"). The pack is built ahead of time from OpenStreetMap `maxspeed` plus road type. The server only learns which state was asked for.
  - Matching GPS points to roads (map matching) and the limit lookup both run on the phone.
  - Roads with no posted limit: a default by road type (interstate 70, residential 25, and so on, per state).
  - Entering a state with no pack: ask before downloading it. Packs refresh now and then, by state.
  - If downloads are declined: a fixed speed the user sets (for example 75 mph).
  - Worldwide: packs come from OpenStreetMap for every country. Large countries are split by state or province (US, Canada, Australia, Germany...); small countries are one pack.
  - Units and defaults follow the region (mph or km/h; default limits by road type per country).
  - Leaving a region: GPS keeps recording; that stretch has no marks until the new region's pack arrives (ask, or auto-download with a Wi-Fi-only option). Marks are worked out from the saved trail after the fact, so once the pack lands the missed stretch is filled in. Unused packs are removed after 90 days; Settings lists them.
  - VPN-proof: the region is chosen from GPS against a small bundled region-border file, never from the IP address, locale or timezone. Test this: an IP or locale for one country with GPS in another must pick the GPS region.
- On the timeline: over-limit stretches get a red tick. Tapping one shows "82 in a 55, during <song>".
- Needs background location ("Always" permission). Say plainly what that costs in battery.

## Privacy
- Location history stays on the phone. Network lookups (place names, speed limits) only happen if the user allows them, asked in plain words, and can be turned off in Settings.

## Hosting
- Speed-limit packs: static files on Cloudflare (R2 behind the CDN), one file per region, versioned. Per-request logging off. The app sends no user ID, account or cookie with a pack download.
- Region-border file and town list ship inside the app.

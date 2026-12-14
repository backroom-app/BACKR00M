# Listening Map (spec, Dec 14)

Owner's idea, not built yet. One writer builds it, test-first, on its own branch from the trusted head.

## Opening it
- A map icon in the toolbar opens a full-screen map with floating Liquid Glass controls.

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
- Overlapping paths: the days being scrubbed to are drawn on top, so a one-off trip stands out from routine routes.

## Speeding marks (a toggle, off by default)
- Speed comes from GPS (CLLocation.speed), sampled while you move.
- Speed limit: Apple gives apps no speed limits. Maximum privacy: never send a road or position.
  - When speeding marks are turned on, ask once to download the state's speed-limit pack ("Download Florida's speed limits, about N MB?"). The pack is built ahead of time from OpenStreetMap `maxspeed` plus road type. The server only learns which state was asked for.
  - Matching GPS points to roads (map matching) and the limit lookup both run on the phone.
  - Roads with no posted limit: a default by road type (interstate 70, residential 25, and so on, per state).
  - Entering a state with no pack: ask before downloading it. Packs refresh now and then, by state.
  - If downloads are declined: a fixed speed the user sets (for example 75 mph).
- On the timeline: over-limit stretches get a red tick. Tapping one shows "82 in a 55, during <song>".
- Needs background location ("Always" permission). Say plainly what that costs in battery.

## Privacy
- Location history stays on the phone. Network lookups (place names, speed limits) only happen if the user allows them, asked in plain words, and can be turned off in Settings.

# ArtistGridKit

A dependency-free Swift package for the (unofficial) ArtistGrid / TrackerHub HTTP services:
artist catalog, per-artist trackers (eras + tracks), fuzzy search, link resolution and downloads.

> ⚠️ These endpoints are undocumented and driven by the ArtistGrid web app. They can change
> at any time and are rate-limited. Cache aggressively (the package does this for you) and be
> polite to the upstream services.

## Endpoints wrapped

| Purpose | Request |
|---|---|
| Artist catalog | `GET https://artists.artistgrid.cx/artists.csv` |
| Full tracker | `GET https://trackerapi.artistgrid.cx/sh/{sheetId}/` |
| Single tab (slug) | `GET https://trackerapi.artistgrid.cx/sh/{sheetId}/tab/{slug}` |
| Single tab (gid) | `GET https://trackerapi.artistgrid.cx/sh/{sheetId}/gid/{gid}` |
| Artist image | `https://assets.artistgrid.cx/{webp\|jpg\|jxl}/{filename}` |

Responses are cached in memory + `Caches/ArtistGridKit` and revalidated with `ETag` /
`If-None-Match`. Tracker payloads can be several megabytes, so prefer the per-tab endpoints.

## Install

**Xcode:** File → Add Package Dependencies… → *Add Local…* → select this folder.

**Package.swift:**
```swift
.package(path: "../ArtistGridKit")
```

Requires iOS 16 / macOS 13+.

## Usage

### Load the catalog and search artists
```swift
import ArtistGridKit

let api = ArtistGridAPI.shared
let artists = try await api.fetchArtists()               // cached + ETag-revalidated

let matches = TrackSearch.artists(artists, matching: "kanye")
```

### Open an artist's tracker and search its tracks
```swift
let tracker = try await api.fetchTracker(sheetId: artist.sheetId)

for era in tracker.eras ?? [] {
    print(era.name, era.tracks.count)
}

let hits = TrackSearch.tracks(in: tracker, matching: "benz")
// hits: [TrackHit] each with .eraName, .eraColor and .track
```

### Resolve a track to a playable / downloadable URL
```swift
if let hit = hits.first,
   let url = await TrackLinkResolver.resolve(track: hit.track) {
    // stream it
    let player = AVPlayer(url: url)
    player.play()
}
```

### Download with progress
```swift
let ext = TrackDownloader.fileExtension(for: url)
let destination = downloadsDir.appendingPathComponent(
    TrackDownloader.suggestedFilename(for: track, fileExtension: ext)
)

try await TrackDownloader.download(from: url, to: destination) { fraction in
    print("\(Int(fraction * 100))%")
}
```

### SwiftUI example
```swift
@main
struct CatalogApp: App {
    var body: some Scene { WindowGroup { ArtistListView() } }
}

struct ArtistListView: View {
    @State private var artists: [Artist] = []
    @State private var query = ""

    var filtered: [Artist] {
        query.isEmpty ? artists : TrackSearch.artists(artists, matching: query)
    }

    var body: some View {
        NavigationStack {
            List(filtered) { artist in
                NavigationLink(artist.name) { TrackerView(artist: artist) }
            }
            .searchable(text: $query)
            .task {
                artists = (try? await ArtistGridAPI.shared.fetchArtists()) ?? []
            }
        }
    }
}

struct TrackerView: View {
    let artist: Artist
    @State private var tracker: V3Response?

    var body: some View {
        List {
            ForEach(tracker?.eras ?? [], id: \.name) { era in
                Section(era.name) {
                    ForEach(era.tracks, id: \.stableID) { track in
                        Text(track.name.title)
                    }
                }
            }
        }
        .task {
            tracker = try? await ArtistGridAPI.shared.fetchTracker(sheetId: artist.sheetId)
        }
    }
}
```

## Link resolution map

| Host in `links[].url` | Resolved to |
|---|---|
| `pillows.su/f/{id}` (or `pillowcase.su`) | `https://api.pillows.su/api/download/{id}` |
| `pixeldrain.com/[du]/{id}` | `https://fuck-unvaulted.artistgrid.cx/{id}` |
| `imgur.gg/…/{id}` | `https://imgur.gg/api/file/{id}` → `cdnUrl` |
| `soundcloud.com/{path}` | `https://sc.monochrome.tf/_/restream/{path}` |
| `drive.google.com/file/d/{id}` | `https://fuck-unvaulted.artistgrid.cx/gd/{id}` |
| `exoshare.org/share/{id}` | `https://fuck-unvaulted.artistgrid.cx/exo/{id}` → `…/files/{fileId}` |
| `juicewrldapi.com/…` | direct |
| YouTube | not resolvable (no file) |

## Testing

```bash
swift test                          # offline unit tests
ARTISTGRID_LIVE=1 swift test        # also hits the real endpoints
```

## Legal

This only talks to publicly reachable endpoints; it does not host or bundle any content.
The catalog concerns leaked / unreleased music — check your local laws and the site's terms
before shipping a product on top of it.

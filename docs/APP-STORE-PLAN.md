# App Store plan: Supabase + Cloudflare R2, and the "Create" tab

Date: Nov 8, 2026. Status: plan only, nothing built yet.

## Decisions (owner, Nov 8 2026)

- **Distribution: App Store.**
- **New tab name: Create** (the "Drops" mentions below mean the Create tab).
- **Unlicensed sources ship as repos only** (user-installed 8spine modules), never built in. For the store
  build this means:
  - the bundled `youtubeMusicDirect` module moves out of the binary into a repo;
  - the Home tab's tracker data (ArtistGrid) becomes a repo;
  - **everything in the Search tab becomes an importable repo (decided Nov 12 2026).** That covers all
    the Apple private web API uses (search suggestions, search ranking, artist pages, playlist pages,
    artist logos, album and artist facts, animated covers) and every catalog source behind Search
    (Apple/iTunes lookup, Deezer, Audius, Genius bios). The store build with no repos installed searches
    only the local library. The module contract needs new host calls first: today it supports only
    `searchTracks`, stream/download URLs and animated artwork.
- **Private APIs: accepted risk** (owner's call). Note that App Review checks with an automated symbol
  scan, so intent doesn't factor in. If a build is rejected under 2.5.1, the LNPopup obfuscated names and
  `_UIPortalView` are where to look first.
- **JSON presets: far future.** Out of scope for now.

## 1. Read this first: review blockers

These are the things App Review is most likely to reject on, in order of risk. The backend work below
doesn't fix any of them, so decide on these (or on a different distribution path) before building it.

| # | Blocker | Guideline | What it would take |
|---|---|---|---|
| 1 | The app is a pixel-for-pixel copy of Apple Music (UI, layout, Apple's own backdrop view), and the project is named "AppleMusicReplica". | 4.1 Copycats, 5.2.5 Apple trademarks | A distinct name, icon and visual identity. Remove the hosted Apple `BackdropView`. |
| 2 | Playback from sources the app has no licence for: YouTube streams, Apple Music web scraping and its web token, tracker leak links (ArtistGrid). | 5.2.1 / 5.2.3 IP, audio from third-party services | Only content the user owns or uploads, or licensed APIs. |
| 3 | Hosting user uploads of comps and Ye edits (leaks and unofficial edits). | 1.2 User-generated content, 5.2 IP | Report and block, moderation, a takedown (DMCA) contact, terms of use. Even with all of these, a catalogue of leaks is a takedown magnet. |
| 4 | Private APIs: `_UIPortalView`, `UICustomViewMenuElement`, and LNPopup's obfuscated selectors (`LNPopupHiddenString`, around 40 private names). | 2.5.1 Public APIs only | Replace them or accept rejection. Obfuscating the strings makes it worse if found. |
| 5 | 8spine modules: JavaScript downloaded from arbitrary URLs that adds sources and features. | 2.5.2 No downloaded code that changes features | Bundle the modules, or drop the feature in the store build. |

### Positioning: an independent, customizable player with presets (from the ChatGPT review)

- **Strongest argument:** an original, extensible player (own branding, code and backend, features Apple
  Music lacks, such as per-track quality inspection and lyric sync offset) where the look is configurable.
- **The Apple Music look stays high risk even as a gallery preset.** Publishing it from a separate
  "community" account doesn't change that: review judges what the app distributes, and presenting your
  own content as community content is misrepresentation. Ship an original default look, and don't ship
  or feature a replica preset.
- **8spine modules fall under 4.7** (sandboxed downloadable software and plug-ins), not a flat 2.5.2 ban.
  4.7 needs: sandboxing (JavaScriptCore with only the host's bridges, which is what we have), no native
  API access beyond what the host grants, an index of the offered software, and every module following
  the guidelines, which includes audio sources being authorized.
- **JSON presets, as the code stands:** no preset system exists yet. The UI is hand-written SwiftUI, and
  customization is the Settings toggles (`ModSettings`). The safe design is presets as **data that
  configures existing components** (colors, fonts, spacing, which components and sections show, their
  order, icon choices, animation curves) and never as code or new behaviour. That keeps them on the
  "content" side of 2.5.2 and 4.7. Community presets then fall under 1.2 (report, block, moderation).

**Distribution options, if the App Store is out:**
- TestFlight: external testers still go through review. Internal testers (up to 100 on your team) don't, but builds expire after 90 days.
- Sideloading via AltStore or SideStore, as today.
- EU alternative marketplaces: notarization only, a lighter check than App Review.

## 2. Mechanical readiness (needed for any store build)

- [ ] `PrivacyInfo.xcprivacy`, with required-reason APIs: UserDefaults (CA92.1), file timestamps (C617.1, the scanner reads creation and modification dates), disk space (E174.1, used by auto-download).
- [ ] App Privacy answers in App Store Connect: account email, user content (uploads), identifiers. Add usage data if analytics are added.
- [ ] Sign in with Apple. Required if any other social login is offered (4.8). Also the simplest primary login.
- [ ] In-app account deletion (5.1.1(v)). Deletes the Supabase user and their R2 objects through an Edge Function.
- [ ] `ITSAppUsesNonExemptEncryption = NO` (HTTPS only).
- [ ] A real bundle id under team `LZ47QLAB4J` (today it's `music.replica`), app icon, launch screen, version and build numbers.
- [x] Release config: strip debug hooks (`AMR_AUTOALBUM`, the snapshot rigs, the `amr-tx.log` and `amr-blink.log` writers, the `DebugSnapshot` gesture).
- [ ] The MusicKit entitlement is commented out in `project.yml`. Keep it that way unless MusicKit is actually used.
- [ ] Global availability (owner, Nov 13 2026). EU listing needs DSA "trader" status once the app earns money, which publishes an address, phone and email on the EU product page: use a virtual-office address and a separate phone/email, never home. Fill {{EU_REP}} in the legal docs.
- [ ] Enroll the developer account as an organization (LLC + free D-U-N-S number) so the store shows the company name, not the owner's legal name. Use a registered-agent address for anything public (DMCA agent, any later EU listing).

## 3. Backend architecture

```
iPhone app ──(Supabase Swift SDK)──> Supabase: Auth, Postgres + RLS, Edge Functions
     │                                              │
     └──(presigned PUT/GET, short-lived)──> Cloudflare R2 bucket (private)
                                            ▲
                         Edge Function signs URLs with R2 keys (never in the app)
```

- **Auth:** Supabase Auth with Sign in with Apple (native `ASAuthorizationAppleIDProvider` → `signInWithIdToken`), plus email magic link.
- **Database (Postgres, RLS on every table):**
  - `profiles` (id = auth.uid, handle, avatar_key)
  - `drops` (id, owner, title, visibility: private/link/public, created_at)
  - `tracks` (id, drop_id, title, artist_text, duration, r2_key, mime, bytes, version, waveform json)
  - `share_links` (id, drop_id, token, expires_at, password_hash null, allow_download bool)
  - `comments` (id, track_id, author, at_seconds, body)
  - `reports`, `blocks` (needed for 1.2)
- **Storage (R2):** one private bucket with keys `u/<uid>/<drop>/<track>/<version>.<ext>`.
  - Uploads: the Edge Function `sign-upload` checks auth and quota and returns a presigned PUT, valid 10 minutes.
  - Playback: the Edge Function `sign-play` checks RLS (owner, collaborator, or a valid share token) and returns a presigned GET, valid about an hour. The existing player plays it as a remote URL; downloads reuse the offline pipeline.
  - No egress fees on R2, which is the main reason to choose it over Supabase Storage for audio.
- **Secrets:** the R2 access key and secret live only in Edge Function env vars. The app ships only the Supabase URL and anon key, which are public by design and protected by RLS.

## 4. New tab: "Drops" (an untitled.stream / Samply-style private audio locker)

**MVP:**
- Sign in. An empty state with an Upload button.
- Upload from Files: m4a, mp3, wav, flac. Show a progress ring, using the downloader's ring component.
- Drops list (grid, reusing `LibraryAlbumCell`), then a drop page (reusing `AlbumDetailView` rows).
- Play through the existing player, with a new `TrackSource.remote(dropTrackID)` resolved through `sign-play`.
- A share link per drop (copy link and QR code). A web player page is a later item.
- Private by default.

**Next:**
- Version history per track (v1, v2… with a "latest" pointer).
- Comments pinned to a point in the track, shown on the scrubber.
- Collaborators (invite by handle, view-only or upload rights).
- Password and expiry on links. Download allowed or blocked.
- Waveforms generated at upload (Edge Function, or computed on the device before upload).
- Offline save through the existing download pipeline.

**Moderation (required for 1.2 if anything is shareable):** report a track, block a user, takedown and email contact, terms of use.

## 5. Decisions needed from you

1. Distribution: App Store (then section 1 has to be resolved first), TestFlight-internal, or sideload/EU?
2. A Supabase project: URL and anon key (create it on supabase.com; free tier is fine to start).
3. A Cloudflare R2 bucket name, plus an access key with read/write on that bucket only. This goes into Supabase Edge Function secrets, not into the app.
4. The tab's name ("Drops" is a placeholder) and whether public (non-link) drops exist at all.

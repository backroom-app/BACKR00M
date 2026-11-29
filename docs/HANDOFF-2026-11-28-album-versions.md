# Handoff: regular + deluxe as one album (Nov 28)

Owner goal: regular and deluxe (and clean/explicit, Taylor's Version style) are ONE album everywhere (Library, search, artist pages). The album page is a carousel of full pages: one version centered, the other peeking at the edge, same feel as the Shuffle/Play button wheel (shared PageSwipeDrag; must not fight the back swipe). The deluxe page shows only songs whose SOUND differs from the regular (strict). A new song title only makes it easier to count as different; audio decides; no audio = keep the song. Clean/explicit: a switch at the bottom of the album page next to the description.

The owner talks through ab-17 (reply there). Other chats: ab-19 / applemusicreplica-34 = Search, applemusicreplica-6e = Library grouping (owns MediaLibrary grouping/guest credits and CatalogIdentity; stay off).

## Done
- SoundMatch.swift (Backend/Local) + SoundMatchTests: strict sound checker. Mac trials in docs/soundmatch-harness (build: swiftc -O -parse-as-library SoundMatch.swift real.swift). Re-encodes (MP3 128-320, Apple AAC 128/256, shifted, quieter) = same; missing hi-hat/snare/crash, EQ +2 dB, narrower stereo (when the song has real stereo) = different. ffmpeg's own AAC 96k reads as different (acceptable: shows extra, never hides). Test audio was deleted on owner's order.
- AlbumVersions.swift (Backend/Local): groups(), folded(), versions(of:in:) (artist + AlbumEditionKey.key, regular = fewest tracks); extras(of:beside:) / cachedExtras = deluxe songs not sound-identical (Store "SoundMatch"). LibraryAlbumIndex.artistKeys made non-private. Committed before a full compile check finished: run scripts/app-typecheck.sh first.
- Search side (applemusicreplica-34): OnlineAlbum.versions: [OnlineAlbum]? (versions[0] = regular) in search results and artist pages.

## Next
1. Show the owner docs/album-versions-still-v1.png (regular centered, deluxe peeking; hue-shifted stand-in) via ab-17; get OK before building.
2. Library grid: LibraryView shownAlbums -> AlbumVersions.folded(...).
3. LocalAlbumView: AlbumVersions.versions(of:in: library.albums); carousel of AlbumDetailView pages (reuse PageSwipeDrag like AlbumActionRow); deluxe songs = cachedExtras ?? extras. OnlineAlbumView(album:): pages from album.versions.
4. Clean/explicit switch next to the description (AlbumDetailView description ~line 731/1413).
5. Tune on Bully + an Ariana deluxe pair once downloadable (copy only those, delete after). Side chats never sign-install.

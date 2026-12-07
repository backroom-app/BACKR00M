#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
app=$PWD/AppleMusicReplica
fail=0
body() {
  [[ -f $2 ]] || return 0
  awk -v name="$1" '
    $0 ~ "func " name "\\(" { copying = 1 }
    copying { print }
    copying && /^    }$/ { exit }
  ' $2
}
need() {
  print -r -- "$1" | grep -qF -- "$2" || { print -r -- "FAIL $3"; fail=1 }
}
never() {
  print -r -- "$1" | grep -qF -- "$2" && { print -r -- "FAIL $3"; fail=1 }
}
images=$app/Backend/Store/ImageStore.swift
store=$app/Backend/Artwork/ArtworkStore.swift
motion=$app/Backend/Artwork/AnimatedArtworkService.swift
remote=$(body fetchRemote $images)
need "$remote" 'ArtworkDownload.data(for: request ?? URLRequest(url: url), limit: ArtworkLimits.stillBytes)' "ImageStore.fetchRemote downloads a cover with no byte limit"
never "$remote" 'URLSession' "ImageStore.fetchRemote downloads around the capped download"
art=$(body fetchRemoteArtwork $store)
need "$art" 'ArtworkDownload.outcome(for: request, limit: ArtworkLimits.stillBytes)' "ArtworkStore.fetchRemoteArtwork saves a cover of any size into Documents/Artwork, or can't tell why a download failed"
need "$art" 'request.timeoutInterval = ArtworkLimits.coverTimeout' "a cover address that never answers holds a Library cover download for a minute on every try"
need "$art" 'guard outcome.isWorthRetrying else { return nil }' "ArtworkStore.fetchRemoteArtwork tries again after a refused answer (too big, or a 4xx page)"
need "$art" 'if let data = outcome.data { return data.isEmpty ? nil : ImageStore.savableCover(data) }' "a cover saved from a web address (a module add, a song download) is written without the pixel size check"
never "$art" 'URLSession' "ArtworkStore.fetchRemoteArtwork downloads around the capped download"
download=$app/Backend/Artwork/ArtworkDownload.swift
facts=$app/Backend/Search/AlbumFactsStore.swift
saved=$(body downloadCover $facts)
need "$saved" 'let data = ImageStore.savableCover(await ArtworkStore.fetchRemoteArtwork(from: remote))' "AlbumFactsStore saves an album cover with its own size limit and a full-size decode check"
never "$saved" 'UIImage(data:' "AlbumFactsStore checks a downloaded album cover with a full-size decode"
never "$(cat $facts)" 'maxCoverBytes' "AlbumFactsStore keeps its own cover byte limit next to ArtworkLimits"
logo=$(body fetchPNG $app/Backend/Search/SearchProvider.swift)
need "$logo" 'ArtworkDownload.data(for: URLRequest(url: url), limit: ArtworkLimits.stillBytes)' "an artist logo downloads with no size limit"
need "$logo" 'guard let data = ImageStore.savableCover(await ArtworkDownload.data(for: URLRequest(url: url), limit: ArtworkLimits.stillBytes)) else {' "an artist logo is saved from the web without the same size and pixel check as covers"
never "$logo" 'URLSession' "an artist logo downloads around the capped download"
never "$logo" 'UIImage(data:' "an artist logo is checked with a full-size decode"
need "$(body canDecode $images)" 'isWithinCeiling(source)' "ImageStore.canDecode accepts a picture over the pixel ceiling"
shown=$(body loadLogoImage $app/Views/Artist/OnlineArtistView.swift)
need "$shown" 'ImageStore.decodeFile(atPath: file.path, maxPixel: 1200)' "the saved artist logo decodes at full size"
never "$shown" 'UIImage(contentsOfFile:' "the saved artist logo decodes at full size"
lock=$(body build $app/Backend/Playback/NowPlayingArtwork.swift)
need "$lock" 'ImageStore.decodeFile(atPath: url.path, maxPixel: NowPlayingArtwork.maxPixel)' "the lock-screen Now Playing cover reads a stored cover file whole before decoding it"
never "$lock" 'Data(contentsOf:' "the lock-screen Now Playing cover reads a stored cover file whole before decoding it"
vitrine=$(body loadCover $app/Vitrine/VitrineNowPlayingAdapter.swift)
need "$vitrine" 'return await ArtworkLoader.uiImage(from: url)' "the Debug Now Playing cover downloads with no size limit and decodes at full size"
never "$vitrine" 'URLSession' "the Debug Now Playing cover downloads around the capped download"
never "$vitrine" 'UIImage(data:' "the Debug Now Playing cover decodes at full size"
cache=$(body cacheLibraryArtwork $app/Backend/Library/DatabaseStore.swift)
batches=$(body saveCovers $app/Backend/Library/DatabaseStore.swift)
need "$batches" 'for _ in 0..<ArtworkLimits.coverFetchesAtOnce {' "DatabaseStore.cacheLibraryArtwork starts every cover download at once"
need "$batches" 'while let result = await group.next() {' "DatabaseStore.cacheLibraryArtwork does not start the next cover download as one finishes"
never "$cache$batches" 'for remote in byURL.keys {' "DatabaseStore.cacheLibraryArtwork starts every cover download at once"
need "$batches" 'if let (remote, file) = result { finished[remote] = file }' "DatabaseStore.cacheLibraryArtwork does not collect finished covers to plant them together"
need "$batches" 'if results.isMultiple(of: ArtworkLimits.coverFetchesAtOnce) {' "DatabaseStore.cacheLibraryArtwork does not plant its covers in small batches"
[[ $(print -r -- "$batches" | grep -cF 'if plantCachedArtwork(finished, lost: &lost) { planted = true }') -eq 2 ]] || { print -r -- "FAIL DatabaseStore.cacheLibraryArtwork does not plant each batch and once more at the end, noting the covers deleted before their plant"; fail=1 }
never "$cache$batches" 'plantCachedArtwork([remote: file]' "DatabaseStore.cacheLibraryArtwork rewrites the whole library once per cover"
need "$(body plantCachedArtwork $app/Backend/Library/DatabaseStore.swift)" 'guard !stored.isEmpty else { return false }' "DatabaseStore reads and compares the whole library to plant no covers"
never "$cache$batches" 'plantCachedArtwork(stored' "DatabaseStore.cacheLibraryArtwork points songs at their saved covers only after every download ends, so a Library scan in between deletes the unreferenced files"
need "$(body plantCachedArtwork $app/Backend/Library/DatabaseStore.swift)" 'FileManager.default.fileExists(atPath: $0.value.path)' "DatabaseStore points songs at a saved cover a Library scan has already deleted"
need "$(body plantCachedArtwork $app/Backend/Library/DatabaseStore.swift)" 'gone = stored.keys.filter { remote in kept[remote] == nil && entries.values.contains { $0.item.artworkURL == remote } }' "a cover a Library scan deleted between its save and its plant is dropped without a note (so its songs keep the web address for good), or is saved again when no song points at its address any more"
need "$cache" 'if !first.lost.isEmpty, await saveCovers(byURL.filter { first.lost.contains($0.key) }).planted { planted = true }' "a cover a Library scan deleted between its save and its plant is not saved again, so its songs keep the web address for good"
sweep=$(body removeUnreferencedArtwork $store)
need "$sweep" 'DatabaseStore.holdingWrites {' "a Library scan lists and deletes unreferenced covers while a cover is being planted, so a song can point at a deleted cover file"
need "$sweep" 'remove(removable(files, holders: currentHolders(besides: outside), regenerating: false))' "the unreferenced cover cleanup does not read the library rows and delete under the library write lock"
wipe=$(body wipeExtractedFiles $store)
need "$wipe" 'DatabaseStore.holdingWrites {' "Reload Library deletes covers while a cover is being planted, so a song can point at a deleted cover file"
need "$wipe" 'remove(removable(files, holders: currentHolders(besides: outside), regenerating: true))' "Reload Library does not read the library rows and delete under the library write lock"
for cleanup in "$sweep" "$wipe"; do
  listed=$(print -r -- "$cleanup" | grep -nF 'let files = listedArtworkFiles()' | head -1 | cut -d: -f1)
  outside=$(print -r -- "$cleanup" | grep -nF 'let outside = heldOutsideLibrary()' | head -1 | cut -d: -f1)
  locked=$(print -r -- "$cleanup" | grep -nF 'DatabaseStore.holdingWrites {' | head -1 | cut -d: -f1)
  [[ -n $listed && -n $outside && -n $locked && $listed -lt $outside && $outside -lt $locked ]] || { print -r -- "FAIL the cover cleanup reads archived songs, playlists and album facts while holding the library write lock (or reads them before listing the folder, so a cover saved in between can be deleted)"; fail=1 }
done
held=$(body currentHolders $store)
never "$held" 'PlaylistStore.savedItems' "the cover cleanup reads every playlist while holding the library write lock"
never "$held" 'savedAlbumCovers()' "the cover cleanup reads every album's facts while holding the library write lock"
need "$held" 'archivedNames().filter { !outside.archived.contains($0) }' "a song archived while the cover cleanup waited for the library write lock loses its cover"
never "$held" 'listArchivedFiles' "the cover cleanup reads the size and date of every archived song while holding the library write lock"
names=$(body archivedNames $store)
need "$names" 'FileManager.default.contentsOfDirectory(atPath: LibraryScanner.archiveFolder.path)' "the cover cleanup lists the Archive folder with more than its names while holding the library write lock"
need "$names" 'LibraryScanner.supportedExtensions.contains(' "the cover cleanup reads saved details for files in the Archive folder that are not songs"
never "$names" 'resourceValues' "the cover cleanup reads the size and date of every archived song while holding the library write lock"
need "$held" 'DatabaseStore.loadTagOverrides()' "the cover cleanup reads tag edits before the library write lock, so a cover picked meanwhile can be deleted"
need "$(body heldOutsideLibrary $store)" 'LibraryScanner.archivedInfo(for: $0.url)?.artworkURL' "the cover cleanup forgets the covers of archived songs"
need "$(body holdingWrites $app/Backend/Library/DatabaseStore.swift)" 'dbWriteLock.withLock { _ in body() }' "DatabaseStore.holdingWrites does not hold the library write lock"
for fn in currentHolders heldOutsideLibrary archivedNames listedArtworkFiles removable remove; do
  held=$(body $fn $store)
  print -r -- "$held" | grep -qE 'mutate|holdingWrites|addToLibrary|dbWriteLock|applyArtworkPass|commitScanResults' && { print -r -- "FAIL ArtworkStore.$fn takes the library write lock again while the cleanup holds it (a deadlock)"; fail=1 }
done
need "$(body data $download)" 'await outcome(for: request, limit: limit).data' "ArtworkDownload.data and ArtworkDownload.outcome download in two different ways"
fetch=$(body fetch $motion)
need "$fetch" 'ArtworkDownload.data(for: URLRequest(url: url), limit: limit)' "AnimatedArtworkService.fetch downloads with no byte limit"
never "$fetch" 'URLSession' "AnimatedArtworkService.fetch downloads around the capped download"
need "$(body movieData $motion)" 'fetch(remote, limit: ArtworkLimits.motionBytes)' "a motion cover video downloads with no byte limit"
variants=$(body bestVariant $motion)
need "$variants" 'fetch(master, limit: ArtworkLimits.playlistBytes)' "the motion cover's main playlist downloads with no byte limit"
need "$variants" 'ArtworkLimits.playlistAddress(lines[index + 1], relativeTo: master)' "the motion cover's variant lines accept file and other non-web addresses"
pieces=$(body download $motion)
need "$pieces" 'fetch(variant.url, limit: ArtworkLimits.playlistBytes)' "the motion cover's variant playlist downloads with no byte limit"
need "$pieces" 'ArtworkLimits.playlistAddress(map, relativeTo: variant.url)' "the motion cover's map line accepts file and other non-web addresses"
need "$pieces" 'ArtworkLimits.playlistAddress(line, relativeTo: variant.url)' "the motion cover's piece lines accept file and other non-web addresses"
need "$pieces" 'fetch(file, limit: ArtworkLimits.motionBytes - movie.count)' "a motion cover's pieces download past the movie's byte limit"
need "$(body hasVideoTrack $motion)" 'ArtworkLimits.isMotionVideo(width: Double(size.width), height: Double(size.height))' "a motion cover video of any pixel size is kept"
cached=$(body cachedAlbumMotionVideo $motion)
need "$cached" 'let file = Self.motionFile("\(id)_\(type)")' "the motion cover lookup builds its file name outside motionFile"
need "$cached" 'guard FileManager.default.fileExists(atPath: file.path) else { return nil }' "a checked motion cover is not handed out at once after a launch"
never "$cached" 'isCheckedMotion' "a checked motion cover is handed out only after a check this launch, so every launch loses motion until the check ends"
never "$(cat $motion)" 'checkedMotionFiles' "AnimatedArtworkService remembers checked motion covers in memory only, so every launch checks them again"
never "$(cat $motion)" 'launchTrim' "the motion cover check starts on the first lookup instead of at app start"
need "$(body albumMotionVideo $motion)" 'let file = await Self.checkedMotion("\(id)_\(type)")' "a motion cover saved by an older build is handed out without the pixel size check"
localize=$(body localizeVideo $motion)
need "$localize" 'let final = motionFile(name)' "a new motion cover is saved under a name other than the checked one"
need "$localize" 'if let cached = await checkedMotion(name) {' "a motion cover saved by an older build is handed out without the pixel size check"
never "$localize" 'if FileManager.default.fileExists(atPath: final.path) { markUsed(final); return final }' "a motion cover saved by an older build is handed out without the pixel size check"
named=$(body motionFile $motion)
need "$named" 'cacheFolder.appendingPathComponent((checked ? checkedPrefix : uncheckedPrefix) + name + ".mp4")' "motion cover file names are not built in one place with a checked and an unchecked prefix"
names=$(grep -nE '"motion[0-9]*_|appendingPathComponent\("motion' $app/Backend/Artwork/*.swift $app/App/*.swift | grep -vE 'static let (checked|unchecked)Prefix = "motion2?_"$')
[[ -z $names ]] || { print -r -- "FAIL a motion cover file name is built outside AnimatedArtworkService.motionFile:"; print -r -- "$names"; fail=1 }
need "$(cat $motion)" 'static let checkedPrefix = "motion2_"' "motion covers checked by this build do not get their own file name"
need "$(cat $motion)" 'static let uncheckedPrefix = "motion_"' "motion covers saved by older builds are not told apart by name"
checked=$(body checkedMotion $motion)
need "$checked" 'if FileManager.default.fileExists(atPath: checked.path) { return checked }' "a motion cover already checked is checked again"
need "$checked" 'motionChecks.withLock({ $0.insert(unchecked.lastPathComponent).inserted })' "the same old motion cover can be checked twice at once"
need "$checked" 'await Work.background(.utility) { Self.hasVideoTrack(unchecked) }' "a saved motion cover is checked on the calling thread, or not with the same check as a new download"
need "$checked" 'FileManager.default.moveItem(at: unchecked, to: checked)' "an old motion cover that passes the check is not kept as checked, so it is checked on every launch"
need "$checked" 'try? FileManager.default.removeItem(at: unchecked)' "a saved motion cover that fails the check is kept"
prepare=$(body prepare $motion)
need "$prepare" 'let name = "\(albumID)_\(type)"' "the lock-screen motion cover is remembered under a name other than its file's"
need "$prepare" 'noMotion[name] = Date()' "a motion cover refused for its size is downloaded again on every prepare"
memo=$(print -r -- "$prepare" | grep -nF 'if recentlyMissed(name) { return }' | head -1 | cut -d: -f1)
fetched=$(print -r -- "$prepare" | grep -nF 'await Self.localizeVideo(' | head -1 | cut -d: -f1)
[[ -n $memo && -n $fetched && $memo -lt $fetched ]] || { print -r -- "FAIL prepare does not check the refused motion covers before downloading one again"; fail=1 }
need "$(body albumMotionVideo $motion)" 'if recentlyMissed(missKey) { return nil }' "prepare and albumMotionVideo remember missing motion covers for different times"
need "$(body recentlyMissed $motion)" 'Date().timeIntervalSince(missedAt) < Self.missLifetime' "a missing motion cover is remembered for no set time"
sweep=$(body sweepMotionFiles $motion)
need "$sweep" 'hasPrefix(uncheckedPrefix)' "the launch sweep does not look for motion covers saved by older builds"
need "$sweep" 'await checkedMotion(' "the launch sweep does not check motion covers saved by older builds"
need "$(cat $app/App/BackroomApp.swift)" 'Work.later(.utility) { await AnimatedArtworkService.sweepMotionFiles() }' "old motion covers are not checked at app start"
bake=$(cat $app/Backend/Artwork/BakeSelfTest.swift)
need "$bake" 'AnimatedArtworkService.motionFile("test")' "the bake test builds its motion file name outside motionFile"
need "$variants" 'ArtworkLimits.motionVariantSide' "the motion cover's variant limit is not the one ArtworkLimits checks videos against"
never "$(cat $motion)" 'maxLongEdge' "AnimatedArtworkService keeps its own variant limit next to ArtworkLimits"
loose=$(grep -nF 'relativeTo:' $motion | grep -vF 'ArtworkLimits.playlistAddress(')
[[ -z $loose ]] || { print -r -- "FAIL AnimatedArtworkService resolves a playlist line outside ArtworkLimits.playlistAddress:"; print -r -- "$loose"; fail=1 }
out=$tmpdir/artwork-download-test
if ! swiftc -swift-version 6 -o "$out" "$app/Backend/Artwork/ArtworkLimits.swift" scripts/tests/artwork-download/main.swift >$tmpdir/build.log 2>&1; then
  echo "FAIL the artwork download test does not build:"; grep -m3 'error:' $tmpdir/build.log; exit 1
fi
SWIFT_BACKTRACE=enable=no "$out" || fail=1
exit $fail

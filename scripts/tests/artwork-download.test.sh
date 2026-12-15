#!/bin/zsh
cd "${0:A:h}/../.."
app=$PWD/Backroom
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
images=$app/Backend/Artwork/ImageStore.swift
store=$app/Backend/Artwork/ArtworkStore.swift
motion=$app/Backend/Artwork/AnimatedArtworkService.swift
remote=$(body fetchRemote $images)
need "$remote" 'ArtworkDownload.data(for: request ?? URLRequest(url: url), limit: ArtworkLimits.stillBytes)' "ImageStore.fetchRemote downloads a cover with no byte limit"
never "$remote" 'URLSession' "ImageStore.fetchRemote downloads around the capped download"
art=$(body fetchRemoteArtwork $store)
need "$art" 'ArtworkDownload.outcome(for: request, limit: ArtworkLimits.stillBytes)' "ArtworkStore.fetchRemoteArtwork saves a cover of any size into Documents/Artwork, or can't tell why a download failed"
need "$art" 'request.timeoutInterval = ArtworkLimits.coverTimeout' "a cover address that never answers holds a Library cover download for a minute on every try"
need "$art" 'return !outcome.isWorthRetrying' "ArtworkStore.fetchRemoteArtwork tries again after a refused answer (too big, or a 4xx page)"
need "$art" 'fetched = data.isEmpty ? nil : ImageStore.savableCover(data)' "a cover saved from a web address (a module add, a song download) is written without the pixel size check"
never "$art" 'URLSession' "ArtworkStore.fetchRemoteArtwork downloads around the capped download"
download=$app/Backend/Artwork/ArtworkDownload.swift
facts=$app/Backend/Search/AlbumFactsStore.swift
saved=$(body downloadCover $facts)
need "$saved" 'let file = await Covers.keep(from: remote, album: Covers.albumKey(title: title, artist: artist), disc: 1)' "AlbumFactsStore saves an album cover with its own size limit and a full-size decode check, or checks it twice"
covers=$app/Backend/Artwork/Covers.swift
need "$(sed -n '/func keep(from remote: URL/,/^    }$/p' $covers)" 'guard let data = await ArtworkStore.fetchRemoteArtwork(from: remote), !data.isEmpty else { return nil }' "AlbumFactsStore saves an album cover with its own size limit and a full-size decode check, or checks it twice"
need "$(body fetch $covers)" 'return await ArtworkStore.fetchRemoteArtwork(from: url, request: request)' "an artist logo downloads with no size limit"
never "$saved" 'UIImage(data:' "AlbumFactsStore checks a downloaded album cover with a full-size decode"
never "$(cat $facts)" 'maxCoverBytes' "AlbumFactsStore keeps its own cover byte limit next to ArtworkLimits"
logo=$(body load $app/Backend/Search/SearchProvider.swift)
need "$logo" 'guard await Covers.load(url, pixels: pixels, keepsOnDisk: true) != nil else {' "an artist logo is saved from the web without the same size and pixel check as covers"
never "$logo" 'URLSession' "an artist logo downloads around the capped download"
never "$logo" 'UIImage(data:' "an artist logo is checked with a full-size decode"
need "$(body canDecode $images)" 'isWithinCeiling(source)' "ImageStore.canDecode accepts a picture over the pixel ceiling"
shown=$(body loadLogoImage $app/Views/Artist/OnlineArtistView.swift)
need "$shown" 'await Covers.load(file, pixels: ArtistLogo.pixels, keepsOnDisk: true)' "the saved artist logo decodes at full size"
never "$shown" 'UIImage(contentsOfFile:' "the saved artist logo decodes at full size"
lock=$(body build $app/Backend/Artwork/NowPlayingArtwork.swift)
need "$lock" 'ImageStore.decodeFile(atPath: url.path, maxPixel: NowPlayingArtwork.maxPixel)' "the lock-screen Now Playing cover reads a stored cover file whole before decoding it"
never "$lock" 'Data(contentsOf:' "the lock-screen Now Playing cover reads a stored cover file whole before decoding it"
vitrine=$(body loadCover $app/Vitrine/VitrineNowPlayingAdapter.swift)
need "$vitrine" 'return await ArtworkLoader.uiImage(from: url)' "the Debug Now Playing cover downloads with no size limit and decodes at full size"
never "$vitrine" 'URLSession' "the Debug Now Playing cover downloads around the capped download"
never "$vitrine" 'UIImage(data:' "the Debug Now Playing cover decodes at full size"
cache=$(body cacheLibraryArtwork $app/Backend/Library/DatabaseStore.swift)
batches=$(body saveCovers $app/Backend/Library/DatabaseStore.swift)
need "$batches" 'for _ in 0..<coverFetchesAtOnce {' "DatabaseStore.cacheLibraryArtwork starts every cover download at once"
need "$batches" 'while let result = await group.next() {' "DatabaseStore.cacheLibraryArtwork does not start the next cover download as one finishes"
never "$cache$batches" 'for remote in byURL.keys {' "DatabaseStore.cacheLibraryArtwork starts every cover download at once"
need "$batches" 'if let (remote, file) = result { finished[remote] = file }' "DatabaseStore.cacheLibraryArtwork does not collect finished covers to plant them together"
need "$batches" 'if results.isMultiple(of: coverFetchesAtOnce) {' "DatabaseStore.cacheLibraryArtwork does not plant its covers in small batches"
[[ $(print -r -- "$batches" | grep -cF 'if plantCachedArtwork(finished, lost: &lost) { planted = true }') -eq 2 ]] || { print -r -- "FAIL DatabaseStore.cacheLibraryArtwork does not plant each batch and once more at the end, noting the covers deleted before their plant"; fail=1 }
never "$cache$batches" 'plantCachedArtwork([remote: file]' "DatabaseStore.cacheLibraryArtwork rewrites the whole library once per cover"
need "$(body plantCachedArtwork $app/Backend/Library/DatabaseStore.swift)" 'guard !stored.isEmpty else { return false }' "DatabaseStore reads and compares the whole library to plant no covers"
never "$cache$batches" 'plantCachedArtwork(stored' "DatabaseStore.cacheLibraryArtwork points songs at their saved covers only after every download ends, so a Library scan in between deletes the unreferenced files"
need "$(body plantCachedArtwork $app/Backend/Library/DatabaseStore.swift)" 'FileManager.default.fileExists(atPath: $0.value.path)' "DatabaseStore points songs at a saved cover a Library scan has already deleted"
need "$(body plantCachedArtwork $app/Backend/Library/DatabaseStore.swift)" 'gone = stored.keys.filter { remote in kept[remote] == nil && entries.values.contains { $0.item.artworkURL == remote } }' "a cover a Library scan deleted between its save and its plant is dropped without a note (so its songs keep the web address for good), or is saved again when no song points at its address any more"
need "$cache" 'if !first.lost.isEmpty, await saveCovers(byURL.filter { first.lost.contains($0.key) }).planted { planted = true }' "a cover a Library scan deleted between its save and its plant is not saved again, so its songs keep the web address for good"
slot=$(body storeSlotArtwork $store)
holdAt=$(print -r -- "$slot" | grep -nF 'if holding { hold(file) }' | head -1 | cut -d: -f1)
existsAt=$(print -r -- "$slot" | grep -nF 'if FileManager.default.fileExists(atPath: file.path) { return file }' | head -1 | cut -d: -f1)
[[ -n $holdAt && -n $existsAt && $holdAt -lt $existsAt ]] || { print -r -- "FAIL a Library cover is not held from the cleanup before it is written, so a cleanup that lists the folder after the write deletes it before its songs point at it"; fail=1 }
need "$slot" 'guard (try? data.write(to: file, options: .atomic)) != nil else {' "a cover write that fails is not let go"
need "$(body savedCover $app/Backend/Library/DatabaseStore.swift)" 'await Covers.keep(from: remote, album: key, disc: sample?.discNumber ?? 1, holding: true)' "a Library cover saved for planting is not held from the cleanup, so a cleanup between its save and its plant deletes it and its songs keep the web address"
need "$(body plantCachedArtwork $app/Backend/Library/DatabaseStore.swift)" 'Covers.letGo(Array(stored.values))' "a Library cover held for planting is never let go, so the cleanup keeps it even after no song points at it"
need "$(body removable $store)" 'var keep = fileNames(holders.userFiles).union(holders.held)' "the cover cleanup deletes covers saved for planting that no song points at yet"
need "$(body currentHolders $store)" 'holders.held = heldNames' "the cover cleanup does not read which covers are held for planting"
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
need "$fetch" 'await ArtworkDownload.outcome(for: request, limit: reads.limit(playlist: playlist), onlyTooBigRefused: true, within: nil)' "AnimatedArtworkService.fetch downloads with no byte limit"
never "$fetch" 'URLSession' "AnimatedArtworkService.fetch downloads around the capped download"
movie=$(body movieData $motion)
need "$movie" 'fetch(remote, playlist: false, reads: &reads)' "a motion cover video downloads with no byte limit"
variants=$(body bestVariant $motion)
need "$movie" 'fetch(remote, playlist: true, reads: &reads)' "the motion cover's main playlist downloads with no byte limit"
need "$variants" 'ArtworkLimits.playlistAddress(lines[index + 1], relativeTo: master)' "the motion cover's variant lines accept file and other non-web addresses"
pieces=$(body pieces $motion)
need "$movie" 'fetch(variant.url, playlist: true, reads: &reads)' "the motion cover's variant playlist downloads with no byte limit"
need "$pieces" 'ArtworkLimits.playlistAddress(map, relativeTo: playlist)' "the motion cover's map line accepts file and other non-web addresses"
need "$pieces" 'ArtworkLimits.playlistAddress(line, relativeTo: playlist)' "the motion cover's piece lines accept file and other non-web addresses"
need "$movie" 'fetch(file, playlist: false, reads: &reads)' "a motion cover's pieces download past the movie's byte limit"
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
names=$(grep -nE '"motion[0-9]*_|appendingPathComponent\("motion' $app/Backend/Artwork/*.swift $app/Core/Artwork/*.swift $app/App/*.swift | grep -vE 'static let (checked|unchecked)Prefix = "motion2?_"$')
[[ -z $names ]] || { print -r -- "FAIL a motion cover file name is built outside AnimatedArtworkService.motionFile:"; print -r -- "$names"; fail=1 }
need "$(cat $motion)" 'static let checkedPrefix = "motion2_"' "motion covers checked by this build do not get their own file name"
need "$(cat $motion)" 'static let uncheckedPrefix = "motion_"' "motion covers saved by older builds are not told apart by name"
checked=$(body checkedMotion $motion)
need "$checked" 'if FileManager.default.fileExists(atPath: checked.path) { return checked }' "a motion cover already checked is checked again"
need "$checked" 'if let check = running[name] { return check }' "the same old motion cover can be checked twice at once"
need "$checked" 'await Work.background(.utility) { Self.hasVideoTrack(unchecked, in: cacheFolder) }' "a saved motion cover is checked on the calling thread, not with the same check as a new download, or without checking it is a file in the motion cover folder"
need "$checked" 'FileManager.default.moveItem(at: unchecked, to: checked)' "an old motion cover that passes the check is not kept as checked, so it is checked on every launch"
need "$checked" 'try? FileManager.default.removeItem(at: unchecked)' "a saved motion cover that fails the check is kept"
prepare=$(body prepare $motion)
need "$prepare" 'let name = "\(albumID)_\(type)"' "the lock-screen motion cover is remembered under a name other than its file's"
sweep=$(body sweepMotionFiles $motion)
need "$sweep" 'hasPrefix(uncheckedPrefix)' "the launch sweep does not look for motion covers saved by older builds"
need "$sweep" 'await checkedMotion(' "the launch sweep does not check motion covers saved by older builds"
need "$(cat $app/App/BackroomApp.swift)" 'Work.later(.utility) { await Covers.sweepMotionFiles() }' "old motion covers are not checked at app start"
bake=$(cat $app/Backend/Artwork/BakeSelfTest.swift)
need "$bake" 'AnimatedArtworkService.motionFile("test")' "the bake test builds its motion file name outside motionFile"
need "$variants" 'ArtworkLimits.motionVariantSide' "the motion cover's variant limit is not the one ArtworkLimits checks videos against"
never "$(cat $motion)" 'maxLongEdge' "AnimatedArtworkService keeps its own variant limit next to ArtworkLimits"
loose=$(grep -nF 'relativeTo:' $motion | grep -vF 'ArtworkLimits.playlistAddress(')
[[ -z $loose ]] || { print -r -- "FAIL AnimatedArtworkService resolves a playlist line outside ArtworkLimits.playlistAddress:"; print -r -- "$loose"; fail=1 }
exit $fail

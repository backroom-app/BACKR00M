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
never "$art" 'URLSession' "ArtworkStore.fetchRemoteArtwork downloads around the capped download"
download=$app/Backend/Artwork/ArtworkDownload.swift
facts=$app/Backend/Search/AlbumFactsStore.swift
saved=$(body downloadCover $facts)
need "$saved" 'let data = ImageStore.savableCover(await ArtworkStore.fetchRemoteArtwork(from: remote))' "AlbumFactsStore saves an album cover with its own size limit and a full-size decode check"
never "$saved" 'UIImage(data:' "AlbumFactsStore checks a downloaded album cover with a full-size decode"
never "$(cat $facts)" 'maxCoverBytes' "AlbumFactsStore keeps its own cover byte limit next to ArtworkLimits"
logo=$(body fetchPNG $app/Backend/Search/SearchProvider.swift)
need "$logo" 'ArtworkDownload.data(for: URLRequest(url: url), limit: ArtworkLimits.stillBytes)' "an artist logo downloads with no size limit"
need "$logo" 'ImageStore.canDecode(data)' "an artist logo is saved without checking its pixel size"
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
need "$cache" 'for _ in 0..<ArtworkLimits.coverFetchesAtOnce {' "DatabaseStore.cacheLibraryArtwork starts every cover download at once"
need "$cache" 'while let result = await group.next() {' "DatabaseStore.cacheLibraryArtwork does not start the next cover download as one finishes"
never "$cache" 'for remote in byURL.keys {' "DatabaseStore.cacheLibraryArtwork starts every cover download at once"
need "$cache" 'if let (remote, file) = result, plantCachedArtwork([remote: file]) { planted = true }' "DatabaseStore.cacheLibraryArtwork points songs at their saved covers only after every download ends, so a Library scan in between deletes the unreferenced files"
never "$cache" 'plantCachedArtwork(stored)' "DatabaseStore.cacheLibraryArtwork points songs at their saved covers only after every download ends, so a Library scan in between deletes the unreferenced files"
need "$(body plantCachedArtwork $app/Backend/Library/DatabaseStore.swift)" 'FileManager.default.fileExists(atPath: $0.value.path)' "DatabaseStore points songs at a saved cover a Library scan has already deleted"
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
need "$(body cachedAlbumMotionVideo $motion)" 'Self.isCheckedMotion(file)' "a motion cover saved by an older build is handed out without the pixel size check"
need "$(body albumMotionVideo $motion)" 'let file = await Self.checkedMotion(Self.motionFile("\(id)_\(type)"))' "a motion cover saved by an older build is handed out without the pixel size check"
localize=$(body localizeVideo $motion)
need "$localize" 'if let cached = await checkedMotion(final) {' "a motion cover saved by an older build is handed out without the pixel size check"
never "$localize" 'if FileManager.default.fileExists(atPath: final.path) { markUsed(final); return final }' "a motion cover saved by an older build is handed out without the pixel size check"
checked=$(body checkedMotion $motion)
need "$checked" 'await Work.background(.utility) { Self.hasVideoTrack(file) }' "a saved motion cover is checked on the calling thread, or not with the same check as a new download"
need "$checked" 'try? FileManager.default.removeItem(at: file)' "a saved motion cover that fails the check is kept"
need "$(body isCheckedMotion $motion)" 'Work.later(.utility) { _ = await Self.checkedMotion(file) }' "a saved motion cover is never checked when it is first asked for without waiting"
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

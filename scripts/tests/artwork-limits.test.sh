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
store=$app/Backend/Artwork/LyricVideoStore.swift
renderer=$app/Backend/Artwork/LyricVideoRenderer.swift
images=$app/Backend/Store/ImageStore.swift
download=$app/Backend/Artwork/ArtworkDownload.swift
cover=$(body coverFile $store)
need "$cover" 'ArtworkDownload.data(for: request, limit: ArtworkLimits.stillBytes)' "LyricVideoStore.coverFile downloads a cover with no byte limit"
need "$cover" 'ImageStore.decodeLockScreen($0)' "LyricVideoStore.coverFile decodes a downloaded cover at full pixel size, or a wide one too small for the lock screen"
need "$cover" 'ImageStore.decodeLockScreenFile(atPath: artURL.path)' "LyricVideoStore.coverFile reads a song's own cover file whole, or a wide one too small for the lock screen"
need "$cover" 'jpegData(compressionQuality:' "LyricVideoStore.coverFile caches the original bytes instead of the downsized cover"
need "$cover" 'ArtworkLimits.isLockScreenCover(width: size?.width, height: size?.height)' "LyricVideoStore.coverFile keeps a full-size cached cover from an older build"
need "$(body stillArtwork $store)" 'ImageStore.decodeLockScreenFile(atPath: url.path)' "LyricVideoStore.stillArtwork decodes the cached cover at full pixel size, or a wide one too small for the lock screen"
need "$(body coverImage $renderer)" 'ImageStore.decodeLockScreenFile(atPath: url.path)' "LyricVideoRenderer reads a cover file at full pixel size, or a wide one too small for the lock screen"
fetched=$(body fetchedCover $renderer)
need "$fetched" 'ArtworkDownload.data(for: request, limit: ArtworkLimits.stillBytes)' "LyricVideoRenderer downloads a cover with no byte limit"
need "$fetched" 'ImageStore.decodeLockScreen(data)' "LyricVideoRenderer decodes a downloaded cover at full pixel size, or a wide one too small for the lock screen"
never "$(cat $app/Backend/Artwork/Lyric*.swift)" 'maxPixel: ArtworkLimits.lockScreenPixels' "a wide lock-screen cover is decoded 1560 on its long side and drawn enlarged"
fill=$(body lockScreenThumbnail $images)
need "$fill" 'ArtworkLimits.canDecode(width: size?.width, height: size?.height)' "the lock-screen decode does not refuse a picture over the pixel ceiling"
need "$fill" 'maxPixel: ArtworkLimits.lockScreenSide(width: size?.width, height: size?.height)' "the lock-screen decode does not size a wide cover by its short side"
full=$(grep -nE 'CGImageSourceCreateImageAtIndex\(|UIImage\(contentsOfFile:|UIImage\(data:|URLSession\.shared\.data\(' $app/Backend/Artwork/Lyric*.swift)
[[ -z $full ]] || { print -r -- "FAIL the lyric video decodes or downloads a cover outside the bounded path:"; print -r -- "$full"; fail=1 }
decode=$(body decode $images)
need "$decode" 'isWithinCeiling(source) else { return nil }' "ImageStore.decode does not refuse a picture over the pixel ceiling"
checked=$(print -r -- "$decode" | grep -nF 'isWithinCeiling(source)' | head -1 | cut -d: -f1)
fallback=$(print -r -- "$decode" | grep -nF 'UIImage(data:' | head -1 | cut -d: -f1)
if [[ -n $fallback && ( -z $checked || $fallback -le $checked ) ]]; then
  print -r -- "FAIL ImageStore.decode falls back to a full-size decode before checking the picture's size"; fail=1
fi
need "$(body decodeFile $images)" 'isWithinCeiling(source) else { return nil }' "ImageStore.decodeFile does not refuse a picture over the pixel ceiling"
need "$(body isWithinCeiling $images)" 'ArtworkLimits.canDecode(' "ImageStore does not check a picture's size against ArtworkLimits"
scanned=$(body fileTrack $app/Backend/Library/LibraryScanner.swift)
need "$scanned" 'if let artworkData = ImageStore.savableCover(artworkData) {' "an imported song's embedded cover is saved into Documents/Artwork with no size or pixel limit"
never "$scanned" 'if let artworkData {' "an imported song's embedded cover is saved into Documents/Artwork with no size or pixel limit"
savable=$(body savableCover $images)
need "$savable" 'data.count <= ArtworkLimits.stillBytes' "a cover is saved with no byte limit"
need "$savable" 'canDecode(data)' "a cover is saved without checking its pixel size"
whole=$(cat $download 2>/dev/null)
fetch=$(body outcome $download)
need "$fetch" 'ArtworkLimits.isWebAddress(request.url)' "ArtworkDownload fetches addresses that are not http or https"
need "$fetch" 'URLSession.shared.dataTask(with: request)' "ArtworkDownload does not keep the caller's request (timeouts, headers, cache policy)"
need "$fetch" 'task.delegate = ' "ArtworkDownload does not read the answer in pieces through its own delegate"
need "$fetch" 'withTaskCancellationHandler' "ArtworkDownload keeps downloading after the caller is cancelled"
need "$fetch" 'task.cancel()' "ArtworkDownload keeps downloading after the caller is cancelled"
need "$whole" 'intake.start(status: (response as? HTTPURLResponse)?.statusCode, expected: response.expectedContentLength)' "ArtworkDownload does not check the answer's status and announced length before reading"
need "$whole" 'completionHandler(accepted ? .allow : .cancel)' "ArtworkDownload reads an answer it refused"
need "$whole" 'intake.add(data)' "ArtworkDownload does not count the pieces it reads"
need "$whole" 'dataTask.cancel()' "ArtworkDownload keeps downloading past the byte limit"
need "$whole" 'didCompleteWithError' "ArtworkDownload never finishes when the download ends"
need "$whole" 'state.intake.finish(failed: error != nil, cancelled: error?.isCancellation == true)' "ArtworkDownload counts a download the caller cancelled as a failure worth another try"
need "$whole" 'Locked(' "ArtworkDownload keeps its shared state outside Locked"
never "$whole" 'bytes(for:' "ArtworkDownload still reads the answer one byte at a time"
never "$(cat $app/Backend/Artwork/ArtworkLimits.swift)" 'func collect' "ArtworkLimits still has the one-byte-at-a-time collect"
out=$tmpdir/artwork-limits-test
if ! swiftc -swift-version 6 -o "$out" "$app/Backend/Artwork/ArtworkLimits.swift" scripts/tests/artwork-limits/main.swift >$tmpdir/build.log 2>&1; then
  echo "FAIL the artwork limits test does not build:"; grep -m3 'error:' $tmpdir/build.log; exit 1
fi
SWIFT_BACKTRACE=enable=no "$out" || fail=1
exit $fail

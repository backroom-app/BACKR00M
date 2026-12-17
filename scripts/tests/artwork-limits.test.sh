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
store=$app/Backend/Artwork/LyricVideoStore.swift
renderer=$app/Backend/Artwork/LyricVideoRenderer.swift
images=$app/Backend/Artwork/ImageStore.swift
download=$app/Backend/Support/BoundedFetch.swift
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
print -r -- "$(body previewFrame $store)" | grep -A1 -F 'guard AddressCheck.isFile(master, inside: clipFolder) else { return nil }' | grep -qF 'let asset = AVURLAsset(url: master)' || { print -r -- "FAIL the lock-screen lyric still opens a clip address with AVFoundation without checking it is a file in the lyric video folder"; fail=1 }
need "$(cat $store)" 'private let folder: URL = LyricVideoStore.clipFolder' "the lyric video folder and the folder its stills are checked against can drift apart"
print -r -- "$(body opened $renderer)" | grep -A1 -F 'guard AddressCheck.isFile(file, inside: AnimatedArtworkService.motionFolder) else { return nil }' | grep -qF 'return AVURLAsset(url: file)' || { print -r -- "FAIL the lyric video opens a moving cover address with AVFoundation without checking it is a file in the motion cover folder"; fail=1 }
need "$(cat $renderer)" 'asset = url.flatMap(Self.opened)' "the lyric video opens a moving cover address with AVFoundation without checking it is a file in the motion cover folder"
print -r -- "$(cat $app/Backend/Artwork/LyricClipRenderer.swift)" | grep -A1 -F 'guard AddressCheck.isFile(motion, inside: AnimatedArtworkService.motionFolder) else { return .noArt }' | grep -qF 'let probe = AVURLAsset(url: motion)' || { print -r -- "FAIL a lyric clip opens a moving cover address with AVFoundation without checking it is a file in the motion cover folder"; fail=1 }
[[ -z $full ]] || { print -r -- "FAIL the lyric video decodes or downloads a cover outside the bounded path:"; print -r -- "$full"; fail=1 }
decode=$(body decode $images)
need "$decode" 'isWithinCeiling(source) else { return nil }' "ImageStore.decode does not refuse a picture over the pixel ceiling"
never "$(cat $images)" 'UIImage(data:' "ImageStore decodes a cover at full size (up to about 200 MB) when the small decode fails"
need "$(body decodeFile $images)" 'isWithinCeiling(source) else { return nil }' "ImageStore.decodeFile does not refuse a picture over the pixel ceiling"
need "$(body isWithinCeiling $images)" 'ArtworkLimits.canDecode(' "ImageStore does not check a picture's size against ArtworkLimits"
scanned=$(body fileTrack $app/Backend/Library/LibraryScanner.swift)
need "$scanned" 'parsedItem.artworkURL = Covers.keep(artworkData, for: parsedItem, filePath: url.path)' "an imported song's embedded cover is saved into Documents/Artwork with no size or pixel limit"
never "$scanned" 'if let artworkData {' "an imported song's embedded cover is saved into Documents/Artwork with no size or pixel limit"
savable=$(body savableCover $images)
need "$savable" 'data.count <= ArtworkLimits.stillBytes' "a cover is saved with no byte limit"
need "$savable" 'canDecode(data)' "a cover is saved without checking its pixel size"
whole=$(cat $download 2>/dev/null)
fetch=$(body answer $download)
need "$fetch" 'BoundedIntake.isWebAddress(request.url)' "BoundedFetch fetches addresses that are not http or https"
need "$fetch" 'URLSession.shared.dataTask(with: request)' "BoundedFetch does not keep the caller's request (timeouts, headers, cache policy)"
need "$fetch" 'task.delegate = ' "BoundedFetch does not read the answer in pieces through its own delegate"
need "$fetch" 'withTaskCancellationHandler' "BoundedFetch keeps downloading after the caller is cancelled"
need "$fetch" 'task.cancel()' "BoundedFetch keeps downloading after the caller is cancelled"
need "$whole" 'intake.start(status: (response as? HTTPURLResponse)?.statusCode, expected: response.expectedContentLength, at: Self.now)' "BoundedFetch does not check the answer's status and announced length before reading"
need "$whole" 'completionHandler(accepted ? .allow : .cancel)' "BoundedFetch reads an answer it refused"
need "$whole" 'intake.add(data, at: Self.now)' "BoundedFetch does not count the pieces it reads"
need "$(cat $app/Backend/Artwork/ArtworkDownload.swift)" 'within: TimeInterval? = ArtworkLimits.coverTotal) async -> ArtworkLimits.Outcome {' "a cover host sending a byte every few seconds holds a still cover download for as long as it likes (no total time)"
need "$whole" 'dataTask.cancel()' "BoundedFetch keeps downloading past the byte limit"
need "$whole" 'didCompleteWithError' "BoundedFetch never finishes when the download ends"
need "$whole" 'state.intake.finish(failed: error != nil, cancelled: error?.isCancellation == true, timedOut: (error as? URLError)?.code == .timedOut)' "BoundedFetch counts a download the caller cancelled, or one that timed out, as a failure worth another try"
need "$whole" 'Locked(' "BoundedFetch keeps its shared state outside Locked"
never "$whole" 'bytes(for:' "BoundedFetch still reads the answer one byte at a time"
never "$(cat $app/Core/Artwork/ArtworkLimits.swift)" 'func collect' "ArtworkLimits still has the one-byte-at-a-time collect"
view=$app/Backend/Artwork/Covers.swift
resolved=$(body fileImage $view)
need "$resolved" 'let source = ImageSource.file(url.path)' "a file cover is kept under another key than its file"
need "$resolved" 'let bucket = ArtworkLimits.decodeBucket(pixels)' "a file cover decodes once for each exact pixel size instead of a few shared sizes"
need "$resolved" 'ImageStore.shared.reusable(source, .plain, atLeast: bucket)' "a file cover decodes again when a larger copy is already cached"
need "$resolved" 'ImageStore.shared.running(source, .plain, atLeast: bucket)' "a file cover decodes again while a larger decode of it is running"
skip=$(print -r -- "$resolved" | grep -nF 'guard !Task.isCancelled else { return nil }' | head -1 | cut -d: -f1)
start=$(print -r -- "$resolved" | grep -nF 'ImageStore.shared.load(' | head -1 | cut -d: -f1)
[[ -n $skip && -n $start && $skip -lt $start ]] || { print -r -- "FAIL a file cover still decodes after the view that asked for it is gone"; fail=1 }
need "$(body image $view)" 'ImageStore.shared.reusable(source, .plain, atLeast: ArtworkLimits.decodeBucket(pixels))' "a file cover cached at a larger size is not shown in a smaller view"
need "$(body reusable $images)" 'ArtworkLimits.reusableSize(' "ImageStore picks a cached copy to reuse outside the size rule in ArtworkLimits"
need "$(body running $images)" 'ArtworkLimits.isReusable($0.key.pixels, for: pixels)' "a file cover waits on a decode in progress more than twice its size and keeps that jagged copy"
need "$(body reusableSize $app/Core/Artwork/ArtworkLimits.swift)" 'isReusable($0, for: pixels)' "a cached copy and a decode in progress are shared by two different size rules"
edits=$app/Views/Album/AlbumEditPanel.swift
need "$(body storeCover $edits)" 'Covers.keepPicked(album: albumTitle, disc: disc)' "a cover picked from Photos or pasted is saved at full size, or saved when it is over the pixel ceiling"
need "$(body keepPicked $app/Backend/Artwork/Covers.swift)" 'guard let data = ImageStore.pickedCover(picked.first(where: ImageStore.canDecode)) else { return nil }' "a cover picked from Photos or pasted is saved at full size, or saved when it is over the pixel ceiling"
picked=$(body pickedCover $images)
need "$picked" 'canDecode(data)' "a picked cover over the pixel ceiling is saved"
need "$picked" 'ArtworkLimits.keepsPickedCover(width: size?.width, height: size?.height, bytes: data.count)' "a picked cover is saved whole whatever its size"
need "$picked" 'thumbnail(source, maxPixel: ArtworkLimits.pickedCoverSide)?.jpegData(compressionQuality: 0.9)' "a big picked cover is not scaled down before it is saved"
pasted=$(body pastedCover $images)
need "$pasted" 'ArtworkLimits.canDecode(' "a pasted picture over the pixel ceiling is encoded whole before any check"
need "$pasted" 'board.data(forPasteboardType: $0)' "a pasted picture is decoded and encoded whole (about 200 MB at the pixel ceiling) before it is scaled down, even when the pasteboard holds its file data"
need "$pasted" 'UTType($0)?.conforms(to: .image) == true' "a pasted picture's file data is looked for under one image type only"
first=$(print -r -- "$pasted" | grep -nF 'board.data(forPasteboardType:' | head -1 | cut -d: -f1)
whole=$(print -r -- "$pasted" | grep -nF 'board.image' | head -1 | cut -d: -f1)
[[ -n $first && -n $whole && $first -lt $whole ]] || { print -r -- "FAIL a pasted picture is decoded whole before its file data is looked for"; fail=1 }
need "$pasted" '.compactMap({ board.data(forPasteboardType: $0) }).first(where: ImageStore.canDecode)' "Paste Image takes the first image type's data even when ImageIO cannot read it (an SVG, for one) and saves nothing"
need "$pasted" 'return { ImageStore.pastedPicture(image) }' "a pasted picture with no file data is encoded on the main thread, or encoded whole before it is scaled down"
never "$pasted" 'jpegData(' "a pasted picture with no file data is encoded whole before it is scaled down"
drawn=$(body pastedPicture $images)
need "$drawn" 'guard let side = ArtworkLimits.pickedCoverSize(width: width, height: height) else { return nil }' "a pasted picture with no file data is not checked against the pixel ceiling, or not scaled like a picked photo"
need "$drawn" 'UIGraphicsImageRenderer(size: size, format: format).jpegData(withCompressionQuality: 0.9)' "a pasted picture with no file data is encoded whole before it is scaled down"
need "$drawn" 'format.scale = 1' "a pasted picture with no file data is drawn at the screen's scale, three times the saved size"
for view in $app/Views/Album/LocalAlbumView.swift $app/Views/Album/TagEditorPopoverView.swift; do
  never "$(cat $view)" 'UIPasteboard.general.image' "${view:t} reads a pasted picture without the pixel ceiling"
  need "$(cat $view)" 'AlbumEdits.pastedCover()' "${view:t} reads a pasted picture without the pixel ceiling"
  never "$(cat $view)" 'jpegData(' "${view:t} encodes a pasted picture whole before it is scaled down"
done
exit $fail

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
motion=$app/Backend/Artwork/AnimatedArtworkService.swift
found=$(body videoURL $motion)
need "$found" 'ArtworkLimits.isMotionAddress(' "a module's motion cover address is used without the https check"
never "$found" 'hasPrefix("http")' "a module's plain http motion cover address is used"
movie=$(body movieData $motion)
need "$movie" 'guard ArtworkLimits.isMotionAddress(remote) else' "a motion cover is downloaded from an address that is not https"
need "$movie" 'var reads = ArtworkLimits.MotionReads(' "a motion cover's playlists and pieces have no total byte limit"
calls=$(print -r -- "$movie" | grep -c 'fetch(')
counted=$(print -r -- "$movie" | grep -c 'reads: &reads')
[[ $calls -ge 4 && $calls -eq $counted ]] || { print -r -- "FAIL a motion cover's playlist or piece is read outside the cover's total"; fail=1 }
fetch=$(body fetch $motion)
need "$fetch" 'ArtworkDownload.outcome(for: request, limit: reads.limit(playlist: playlist))' "a motion cover read is not capped at what the cover has left"
need "$fetch" 'reads.took(data.count)' "a motion cover read does not count against the cover's total"
need "$(body pieces $motion)" 'files.count <= ArtworkLimits.motionPieces' "a motion cover's media playlist may list any number of files"
never "$(cat $motion)" 'maxMovieFiles' "AnimatedArtworkService keeps its own piece limit next to ArtworkLimits"
track=$(body hasVideoTrack $motion)
need "$track" 'ArtworkLimits.isMotionLength(seconds: CMTimeGetSeconds(asset.duration))' "a motion cover video of any length is saved and cropped"
need "$track" 'ArtworkLimits.isMotionVideo(width: Double(size.width), height: Double(size.height))' "a motion cover video of any pixel size is kept"
crop=$(body crop $motion)
need "$crop" 'let length = CMTimeMinimum(asset.duration, CMTime(seconds: ArtworkLimits.motionSeconds, preferredTimescale: 600))' "the motion cover crop does not stop at the length limit"
need "$crop" 'instruction.timeRange = CMTimeRange(start: .zero, duration: length)' "the motion cover crop draws past the length limit"
need "$crop" 'session.timeRange = CMTimeRange(start: .zero, duration: length)' "the motion cover crop writes past the length limit"
never "$crop" 'duration: asset.duration)' "the motion cover crop runs over the whole video, whatever its length"
out=$tmpdir/motion-cover-test
if ! swiftc -swift-version 6 -o "$out" "$app/Backend/Artwork/ArtworkLimits.swift" scripts/tests/motion-cover/main.swift >$tmpdir/build.log 2>&1; then
  echo "FAIL the motion cover test does not build:"; grep -m3 'error:' $tmpdir/build.log; exit 1
fi
SWIFT_BACKTRACE=enable=no "$out" || fail=1
exit $fail

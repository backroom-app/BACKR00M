#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
check=scripts/tests/listener-facing-error/adopters.py
app=Backroom
fail=0
python3 $check $app || fail=1
mkdir -p $tmpdir/good/Core/Playback $tmpdir/good/Backend/Playback $tmpdir/good/Backend/Modules
for f in Core/Playback/PlainReason.swift Core/Playback/PlayedSource.swift Core/Playback/StallWatch.swift \
  Core/Playback/SourceBlock.swift Core/Playback/OfflineCopyHint.swift \
  Backend/Playback/PlaybackCoordinator.swift Backend/Playback/PlayedSources.swift Backend/Modules/ModuleEngine.swift; do
  cp $app/$f $tmpdir/good/$f
done
python3 $check $tmpdir/good > /dev/null || { print "FAIL: the real adopters alone pass"; fail=1 }
for name planted in \
  extension 'extension URLError: ListenerFacingError {}' \
  struct 'struct UploadError: Error, ListenerFacingError { let words: String }' \
  alias 'typealias Spoken = ListenerFacingError' \
  split $'struct ModuleError: LocalizedError,\n    ListenerFacingError {}'; do
  rm -rf $tmpdir/bad; cp -R $tmpdir/good $tmpdir/bad
  print -r -- $planted > $tmpdir/bad/Backend/Playback/Planted.swift
  python3 $check $tmpdir/bad > /dev/null && { print "FAIL: a new adopter ($name) passes"; fail=1 }
done
rm -rf $tmpdir/bad; cp -R $tmpdir/good $tmpdir/bad
print -r -- 'struct PlaybackError: LocalizedError, Equatable, ListenerFacingError {' > $tmpdir/bad/Backend/Playback/Second.swift
python3 $check $tmpdir/bad > /dev/null && { print "FAIL: a second PlaybackError adopting it in another file passes"; fail=1 }
rm -rf $tmpdir/bad; cp -R $tmpdir/good $tmpdir/bad
sed -i.orig 's/, ListenerFacingError {/ {/' $tmpdir/bad/Backend/Playback/PlaybackCoordinator.swift
python3 $check $tmpdir/bad > /dev/null && { print "FAIL: PlaybackError no longer adopting it passes"; fail=1 }
mkdir -p $tmpdir/empty
python3 $check $tmpdir/empty > /dev/null && { print "FAIL: an empty folder passes"; fail=1 }
python3 $check $tmpdir/missing > /dev/null && { print "FAIL: a missing folder passes"; fail=1 }
exit $fail

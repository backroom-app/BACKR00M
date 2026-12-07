#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
app=$PWD/AppleMusicReplica
fail=0
load=$app/Backend/Albums/SoundMatch.swift
check=$app/Backend/Albums/AlbumVersions.swift
grep -qF 'SoundMatchLimits.shouldDecode(' $load || { print -r -- "FAIL SoundMatch.load decodes a file without checking its length and size first"; fail=1 }
grep -qF 'SoundMatchLimits.mostFrames(' $load || { print -r -- "FAIL SoundMatch.load keeps decoding with no frame limit"; fail=1 }
grep -qF 'SoundMatchLimits.shouldTry(' $check || { print -r -- "FAIL SameRecording.check retries a pair that failed, at every launch"; fail=1 }
marked=$(grep -nF 'tries.put(' $check | head -1 | cut -d: -f1)
decoded=$(grep -nF 'await sameSound(' $check | head -1 | cut -d: -f1)
if [[ -z $marked || -z $decoded || $marked -ge $decoded ]]; then
  print -r -- "FAIL SameRecording.check must save the try before it decodes, so a check that gets the app killed is not repeated"; fail=1
fi
skipped=$(grep -nF 'SoundMatchLimits.lengthsTooFarApart(' $check | head -1 | cut -d: -f1)
loaded=$(grep -nF 'await SoundMatch.load(' $check | head -1 | cut -d: -f1)
if [[ -z $skipped || -z $loaded || $skipped -ge $loaded ]]; then
  print -r -- "FAIL SameRecording decodes two songs whose lengths are too far apart to ever match"; fail=1
fi
grep -A6 'name: "SoundMatch",' $check | grep -qF 'discardAfter: .infinity' || {
  print -r -- "FAIL sound verdicts expire after 30 days, so the whole duplicate set is decoded again every month"; fail=1
}
grep -qF 'SameRecording.filesReplaced(' $app/Backend/Library/LibraryScanner.swift || {
  print -r -- "FAIL a song file changed outside the app keeps its old sound verdicts for good"; fail=1
}
if sed -n '/static func check(/,/^    }$/p' $check | grep -qF 'return false'; then
  print -r -- "FAIL a pair given up after failed tries is saved as different for good and never tried again"; fail=1
fi
sed -n '/static func known(/,/^    }$/p' $check | grep -qF 'gaveUp(' || {
  print -r -- "FAIL a pair given up after failed tries is not known as different, so every screen asks again"; fail=1
}
out=$tmpdir/sound-match-limits-test
if ! swiftc -swift-version 6 -o "$out" "$app/Backend/Albums/SoundMatchLimits.swift" scripts/tests/sound-match-limits/main.swift >$tmpdir/build.log 2>&1; then
  echo "FAIL the sound match limits test does not build:"; grep -m3 'error:' $tmpdir/build.log; exit 1
fi
SWIFT_BACKTRACE=enable=no "$out" || fail=1
exit $fail

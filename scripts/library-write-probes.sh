#!/bin/zsh
cd "${AMR_GUARD_ROOT:-${0:A:h}/..}" || exit 1
command -v xcodebuild >/dev/null 2>&1 || exec zsh scripts/skip-step.sh "library-write-probes: no xcodebuild, skipped"
[[ -n $AMR_PROBES_LOCKED ]] || AMR_PROBES_LOCKED=1 exec /usr/bin/lockf -k -t 3600 /tmp/amr-build.lockfile zsh "$PWD/scripts/library-write-probes.sh" "$@"
probes=Backroom/Debug/LibraryWriteProbes.swift
expected=(
  playlistDeleteWithoutToken "missing argument for parameter #1 in call"
  favoriteToggleWithoutToken "missing argument for parameter #1 in call"
  diskWriterOutside "'disk' is inaccessible due to 'fileprivate' protection level"
  secondStateOnDisk "'disk' is inaccessible due to 'fileprivate' protection level"
  tokenMadeOutside "'LibraryWrite' initializer is inaccessible due to 'fileprivate' protection level"
  shelfBuiltWithoutToken "missing argument for parameter #2 in call"
  shelfSetWithoutToken "missing argument for parameter #2 in call"
  shelfValueAssigned "cannot assign to property: 'value' setter is inaccessible"
  savedFileReached "'file' is inaccessible due to 'fileprivate' protection level"
  favoritesFormatReached "'format' is inaccessible due to 'fileprivate' protection level"
  wipeWithoutToken "missing argument for parameter #2 in call"
  clearWithoutToken "missing argument for parameter #2 in call"
)
DD="$HOME/Library/Developer/Xcode/DerivedData/amr-probes"
scripts/ensure-metal-toolchain.sh || exit 1
xcodegen generate --quiet || exit 1
scripts/refresh-stub-cache.sh "$DD"
out=$(xcodebuild -project Backroom.xcodeproj -scheme Backroom -configuration Debug \
  -destination 'generic/platform=iOS' -derivedDataPath "$DD" \
  CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO \
  'SWIFT_ACTIVE_COMPILATION_CONDITIONS=$(inherited) LIBRARY_WRITE_PROBES' build 2>&1)
errors=$(print -r -- "$out" | grep -E '(^|[[:space:]])error: ' | sort -u)
fail=0
other=$(print -r -- "$errors" | grep -v "${probes:t}:" | grep -v '/Views/MCUI/' | grep -v '^$')
[[ -z $other ]] || { print -r -- "library-write-probes: the app fails to compile outside the probe file:"; print -r -- "$other" | head -20; fail=1 }
for name want in $expected; do
  line=$(grep -nw -- "$name" $probes | head -1 | cut -d: -f1)
  [[ -n $line ]] || { print -r -- "library-write-probes: $name is not in $probes"; fail=1; continue }
  print -r -- "$errors" | grep -F "${probes:t}:$line:" | grep -qF "error: $want" \
    && print -r -- "ok: $name is refused: $want" \
    || { print -r -- "library-write-probes: $name (line $line) compiled or failed otherwise; it must fail with: $want"; print -r -- "$errors" | grep -F "${probes:t}:$line:" | head -3; fail=1 }
done
exit $fail

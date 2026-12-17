#!/bin/zsh
cd "${AMR_GUARD_ROOT:-${0:A:h}/..}" || exit 1
command -v xcodebuild >/dev/null 2>&1 || exec zsh scripts/skip-step.sh "library-write-probes: no xcodebuild, skipped"
[[ -n $AMR_PROBES_LOCKED ]] || AMR_PROBES_LOCKED=1 exec /usr/bin/lockf -k -t 3600 /tmp/amr-build.lockfile zsh "$PWD/scripts/library-write-probes.sh" "$@"
probes=Backroom/Debug/LibraryWriteProbes.swift
table=scripts/library-write-probes.tsv
[[ -s $table ]] || { print -r -- "library-write-probes: $table is missing or empty: it must list every probe of $probes with the error it must fail with"; exit 1 }
rows=$(grep -c '[^[:space:]]' $table)
(( rows > 0 )) || { print -r -- "library-write-probes: $table has no rows: it must list every probe of $probes with the error it must fail with"; exit 1 }
DD="$HOME/Library/Developer/Xcode/DerivedData/amr-probes"
scripts/ensure-metal-toolchain.sh || exit 1
xcodegen generate --quiet || exit 1
scripts/refresh-stub-cache.sh "$DD"
out=$(xcodebuild -project Backroom.xcodeproj -scheme Backroom -configuration Debug \
  -destination 'generic/platform=iOS' -derivedDataPath "$DD" \
  CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO \
  'SWIFT_ACTIVE_COMPILATION_CONDITIONS=$(inherited) LIBRARY_WRITE_PROBES' build 2>&1)
# Newer Swift repeats each error under its source line ("   |   `- error: ..."), with no file name; keep only the real ones.
errors=$(print -r -- "$out" | grep -vE '^[[:space:]]*[0-9]*[[:space:]]*\|' | grep -E '(^|[[:space:]])error: ' | sort -u)
fail=0
oks=0
other=$(print -r -- "$errors" | grep -v "${probes:t}:" | grep -v '/Views/MCUI/' | grep -v '^$')
[[ -z $other ]] || { print -r -- "library-write-probes: the app fails to compile outside the probe file:"; print -r -- "$other" | head -20; fail=1 }
while IFS=$'\t' read -r name want; do
  [[ $name == *[^[:space:]]* ]] || continue
  line=$(grep -nw -- "$name" $probes | head -1 | cut -d: -f1)
  [[ -n $line ]] || { print -r -- "library-write-probes: $name is not in $probes"; fail=1; continue }
  print -r -- "$errors" | grep -F "${probes:t}:$line:" | grep -qF "error: $want" \
    && { print -r -- "ok: $name is refused: $want"; (( ++oks )) } \
    || { print -r -- "library-write-probes: $name (line $line) compiled or failed otherwise; it must fail with: $want"; print -r -- "$errors" | grep -F "${probes:t}:$line:" | head -3; fail=1 }
done < $table
(( oks == rows )) || { print -r -- "library-write-probes: $oks ok lines for $rows rows of $table: every row must be proven (a last row with no line end is not read)"; fail=1 }
exit $fail

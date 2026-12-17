#!/bin/zsh
cd "${AMR_GUARD_ROOT:-${0:A:h}/..}" || exit 1
command -v xcodebuild >/dev/null 2>&1 || exec zsh scripts/skip-step.sh "library-write-probes: no xcodebuild, skipped"
[[ -n $AMR_PROBES_LOCKED ]] || AMR_PROBES_LOCKED=1 exec /usr/bin/lockf -k -t 3600 /tmp/amr-build.lockfile zsh "$PWD/scripts/library-write-probes.sh" "$@"
probes=(Backroom/Debug/*Probes.swift(N))
(( $#probes )) || { print -r -- "library-write-probes: no Backroom/Debug/*Probes.swift"; exit 1 }
table_of() { print -r -- "scripts/$(print -r -- ${1:t:r} | sed -E 's/([a-z0-9])([A-Z])/\1-\2/g' | tr '[:upper:]' '[:lower:]').tsv" }
fail=0
rows=0
flags=()
for probe in $probes; do
  table=$(table_of $probe)
  [[ -s $table ]] || { print -r -- "library-write-probes: $table is missing or empty: it must list every probe of $probe with the error it must fail with"; fail=1; continue }
  n=$(grep -c '[^[:space:]]' $table)
  (( n > 0 )) || { print -r -- "library-write-probes: $table has no rows: it must list every probe of $probe with the error it must fail with"; fail=1; continue }
  (( rows += n ))
  first=$(head -1 $probe)
  [[ $first == '#if '* ]] && flags+=(${first#'#if '})
done
(( fail == 0 )) || exit 1
DD="$HOME/Library/Developer/Xcode/DerivedData/amr-probes"
scripts/ensure-metal-toolchain.sh || exit 1
xcodegen generate --quiet || exit 1
scripts/refresh-stub-cache.sh "$DD"
out=$(xcodebuild -project Backroom.xcodeproj -scheme Backroom -configuration Debug \
  -destination 'generic/platform=iOS' -derivedDataPath "$DD" \
  -IDEBuildingContinueBuildingAfterErrors=YES \
  CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO \
  "SWIFT_ACTIVE_COMPILATION_CONDITIONS=\$(inherited) ${flags[*]}" build 2>&1)
errors=$(print -r -- "$out" | grep -vE '^[[:space:]]*[0-9]*[[:space:]]*\|' | grep -E '(^|[[:space:]])error: ' | sort -u)
oks=0
other=$errors
for probe in $probes; do other=$(print -r -- "$other" | grep -v "${probe:t}:"); done
other=$(print -r -- "$other" | grep -v '/Views/MCUI/' | grep -v '^$')
[[ -z $other ]] || { print -r -- "library-write-probes: the app fails to compile outside the probe files:"; print -r -- "$other" | head -20; fail=1 }
for probe in $probes; do
  while IFS=$'\t' read -r name want; do
    [[ $name == *[^[:space:]]* ]] || continue
    line=$(grep -nw -- "$name" $probe | head -1 | cut -d: -f1)
    [[ -n $line ]] || { print -r -- "library-write-probes: $name is not in $probe"; fail=1; continue }
    print -r -- "$errors" | grep -F "${probe:t}:$line:" | grep -qF "error: $want" \
      && { print -r -- "ok: $name is refused: $want"; (( ++oks )) } \
      || { print -r -- "library-write-probes: $name (line $line) compiled or failed otherwise; it must fail with: $want"; print -r -- "$errors" | grep -F "${probe:t}:$line:" | head -3; fail=1 }
  done < $(table_of $probe)
done
(( oks == rows )) || { print -r -- "library-write-probes: $oks ok lines for $rows table rows: every row must be proven (a last row with no line end is not read)"; fail=1 }
exit $fail

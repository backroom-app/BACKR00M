#!/bin/zsh
cd "${AMR_GUARD_ROOT:-${0:A:h}/..}" || exit 1
pbx=${1:-AppleMusicReplica.xcodeproj/project.pbxproj}
yml=${2:-project.yml}
fail=0
settings=(
  STRIP_INSTALLED_PRODUCT YES
  STRIP_STYLE all
  DEPLOYMENT_POSTPROCESSING YES
  COPY_PHASE_STRIP YES
  SWIFT_OPTIMIZATION_LEVEL '"-O"'
  DEBUG_INFORMATION_FORMAT '"dwarf-with-dsym"'
  GCC_SYMBOLS_PRIVATE_EXTERN YES
  DEAD_CODE_STRIPPING YES
)
releaseOnly=(STRIP_INSTALLED_PRODUCT STRIP_STYLE DEPLOYMENT_POSTPROCESSING COPY_PHASE_STRIP GCC_SYMBOLS_PRIVATE_EXTERN)

config() {
  awk -v id="PRODUCT_BUNDLE_IDENTIFIER = $1;" -v name="name = $2;" '
    /isa = XCBuildConfiguration;/ { buf = ""; inside = 1 }
    inside { buf = buf $0 "\n" }
    inside && /^[ \t]*name = / { if (index(buf, id) && index($0, name)) printf "%s", buf; inside = 0 }
  ' $pbx
}
release=$(config backroom.backroom.backroom Release)
debug=$(config com.thirdparty.musicreplica Debug)
[[ -n $release ]] || { print -r -- "release-strip: the app's Release settings (backroom.backroom.backroom) were not found in $pbx"; exit 1 }
[[ -n $debug ]] || { print -r -- "release-strip: the app's Debug settings (com.thirdparty.musicreplica) were not found in $pbx"; exit 1 }

yamlRelease=$(awk '
  /^  AppleMusicReplica:$/ { target = 1; next }
  target && /^  [^ ]/ { target = 0 }
  target && /^        Release:$/ { inside = 1; next }
  inside { match($0, /^ */); if (RLENGTH <= 8 && length($0) > RLENGTH) inside = 0 }
  inside { print }
' $yml)
yamlDebug=$(awk '
  /^  AppleMusicReplica:$/ { target = 1; next }
  target && /^  [^ ]/ { target = 0 }
  target && /^        Debug:$/ { inside = 1; next }
  inside { match($0, /^ */); if (RLENGTH <= 8 && length($0) > RLENGTH) inside = 0 }
  inside { print }
' $yml)
[[ -n $yamlRelease ]] || { print -r -- "release-strip: the app's Release settings were not found in $yml"; exit 1 }

for key value in $settings; do
  print -r -- "$release" | grep -qE "^[[:space:]]*$key = ${value//\"/\\\"};" \
    || { print -r -- "release-strip: the app's Release build needs $key = $value in $pbx"; fail=1 }
  print -r -- "$yamlRelease" | grep -qE "^[[:space:]]*$key: ${value//\"/\"?}\$" \
    || { print -r -- "release-strip: the app's Release build needs $key: ${value//\"/} in $yml (xcodegen rewrites the project from it)"; fail=1 }
done
for key in $releaseOnly; do
  print -r -- "$debug" | grep -qE "^[[:space:]]*$key = (YES|all);" \
    && { print -r -- "release-strip: $key is for Release only, not the app's Debug build ($pbx)"; fail=1 }
  print -r -- "$yamlDebug" | grep -qE "^[[:space:]]*$key: (YES|all)\$" \
    && { print -r -- "release-strip: $key is for Release only, not the app's Debug build ($yml)"; fail=1 }
done
grep -q SWIFT_REFLECTION_METADATA_LEVEL $pbx $yml \
  && { print -r -- "release-strip: SWIFT_REFLECTION_METADATA_LEVEL must stay unset (the app uses Mirror)"; fail=1 }
exit $fail

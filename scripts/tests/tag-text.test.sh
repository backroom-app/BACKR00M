#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
app=$PWD/AppleMusicReplica
fail=0
for place in \
  "Backend/Library/LibraryScanner.swift:withCappedTags()" \
  "Backend/Library/DatabaseStore.swift:withCappedTags()" \
  "Backend/Modules/ModuleEngine.swift:TagText.cappedLine(" \
  "Backend/Create/CreateService.swift:withCappedTags()" \
  "Views/Trackers/ArtistCatalogView.swift:withCappedTags()"; do
  file=${place%%:*}; call=${place#*:}
  if ! grep -qF -- "$call" "$app/$file"; then
    print -r -- "FAIL $file takes song text in without capping it ($call)"; fail=1
  fi
done
out=$tmpdir/tag-text-test
if ! swiftc -swift-version 6 -o "$out" "$app/Backend/Support/TagText.swift" "$app/Backend/Models/MusicModels.swift" scripts/tests/tag-text/main.swift >$tmpdir/build.log 2>&1; then
  echo "FAIL the tag text test does not build:"; grep -m3 'error:' $tmpdir/build.log; exit 1
fi
SWIFT_BACKTRACE=enable=no "$out" || fail=1
exit $fail

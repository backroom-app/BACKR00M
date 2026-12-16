#!/bin/zsh
cd "${0:A:h}/../.."
. scripts/tests/lib/needs-swiftc.sh
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
app=$PWD/Backroom
fail=0
out=$tmpdir/app-data-registry-test
if swiftc -swift-version 6 -o "$out" $app/Backend/SavedData/AppDataRegistry.swift $app/Core/Shared/Hex.swift $app/Core/Store/StableJSON.swift \
  scripts/tests/app-data-registry/stubs.swift scripts/tests/app-data-registry/main.swift >$tmpdir/build.log 2>&1; then
  mkdir -p $tmpdir/work
  "$out" $tmpdir/work || fail=1
else
  echo "FAIL the saved-data check test does not build:"; grep -m3 'error:' $tmpdir/build.log; fail=1
fi
grep -q 'AppDataRegistry.changes()' $app/App/BackroomApp.swift \
  || { echo "FAIL the saved-data check still runs before ContentView, in the App"; fail=1 }
[[ $fail -eq 0 ]] && echo "ok: app data registry"
exit $fail

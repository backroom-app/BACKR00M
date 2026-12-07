#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
app=$PWD/AppleMusicReplica
fail=0
out=$tmpdir/saved-json-numbers-test
if swiftc -swift-version 6 -o "$out" $app/Backend/Store/StableJSON.swift scripts/tests/saved-json-numbers/main.swift >$tmpdir/build.log 2>&1; then
  SWIFT_BACKTRACE=enable=no "$out" 2>&1 || { echo "FAIL a saved file with a number that is not real stops saving"; fail=1 }
else
  echo "FAIL the saved JSON numbers test does not build:"; grep -m3 'error:' $tmpdir/build.log; fail=1
fi
grep -q 'decode: { try StableJSON.decoder().decode(Value.self, from: $0) }' $app/Backend/Store/SavedFile.swift \
  || { echo "FAIL saved files read back with the same number rules they are written with"; fail=1 }
[[ $fail -eq 0 ]] && echo "ok: saved json numbers"
exit $fail

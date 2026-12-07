#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
app=$PWD/AppleMusicReplica
keychain=$app/Backend/Support/KeychainStore.swift
fail=0
out=$tmpdir/sealed-place-test
if swiftc -o "$out" AppleMusicReplica/Backend/Store/SealedPlace.swift scripts/tests/sealed-place/main.swift >$tmpdir/build.log 2>&1; then
  mkdir -p $tmpdir/work
  "$out" $tmpdir/work || fail=1
else
  echo "FAIL the sealed place test does not build:"; grep -m3 'error:' $tmpdir/build.log; fail=1
fi
awk '/static func sealedFile\(/,/^    }$/' $keychain | grep -q 'SealedPlace\.live\.adopt(' || { echo "FAIL KeychainStore moves its sealed file out of Documents before the first read"; fail=1 }
awk '/static func sealedFile\(/,/^    }$/' $keychain | grep -q 'SavedFile(url: place\.url, backupURL: place\.backupURL' || { echo "FAIL KeychainStore reads its sealed file where SealedPlace put it"; fail=1 }
grep -q 'static let file = sealedFile()' $keychain || { echo "FAIL KeychainStore's sealed file comes from sealedFile()"; fail=1 }
grep -nE 'CredentialsFile\.name|Credentials\.json' $app/Backend/Store/AppDataRegistry.swift && { echo "FAIL the sealed file is not one of the app's tracked Documents files"; fail=1 }
exit $fail

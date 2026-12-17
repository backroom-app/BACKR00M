#!/bin/zsh
cd "${0:A:h}/../.."
. scripts/tests/lib/needs-swiftc.sh
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
app=$PWD/Backroom
engine=$app/Backend/Modules/ModuleEngine.swift
fail=0
out=$tmpdir/module-storage-sealed-test
if swiftc -o "$out" Backroom/Core/Modules/ModuleMoves.swift scripts/tests/module-storage-sealed/main.swift >$tmpdir/build.log 2>&1; then
  "$out" || fail=1
else
  echo "FAIL the sealed module storage test does not build:"; grep -m3 'error:' $tmpdir/build.log; fail=1
fi
bridge=$(awk '/func storage\(_ key: String/,/__nativeRemove" as NSString/' $engine)
[[ -n $bridge ]] || { echo "FAIL the AsyncStorage bridge in ModuleEngine was not found (moved?)"; exit 1 }
print -r -- "$bridge" | grep -qE 'defaults\.(set|string|object|removeObject)\(' && { echo "FAIL module AsyncStorage still reads or writes UserDefaults"; fail=1 }
print -r -- "$bridge" | grep -q 'KeychainStore\.fileValue(' || { echo "FAIL module AsyncStorage reads from the sealed store"; fail=1 }
[[ $(print -r -- "$bridge" | grep -c 'KeychainStore\.updateFileValues(prefix: ModuleOrigin\.storagePrefix)') -ge 2 ]] || { echo "FAIL module AsyncStorage saves and removes in the sealed store"; fail=1 }
print -r -- "$bridge" | grep -q 'sealPlainStorage()' || { echo "FAIL module AsyncStorage moves values saved in UserDefaults before the first read"; fail=1 }
print -r -- "$bridge" | grep -q 'ModuleOrigin\.stored(key, in: prefix)' || { echo "FAIL module AsyncStorage keeps its per-module, per-address names"; fail=1 }
awk '/func sealPlainStorage\(\)/,/^    }$/' $engine | grep -q 'ModuleOrigin\.sealPlainStorage(' || { echo "FAIL old UserDefaults module storage is moved by ModuleOrigin.sealPlainStorage"; fail=1 }
awk '/private func forgetStorage\(/,/^    }$/' $engine | grep -q 'KeychainStore\.updateFileValues(prefix: stored)' || { echo "FAIL removing a module deletes its sealed storage"; fail=1 }
exit $fail

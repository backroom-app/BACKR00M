#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
app=$PWD/AppleMusicReplica
engine=$app/Backend/Modules/ModuleEngine.swift
fail=0
out=$tmpdir/module-origin-test
if swiftc -o "$out" AppleMusicReplica/Backend/Modules/ModuleMoves.swift scripts/tests/module-origin/main.swift >$tmpdir/build.log 2>&1; then
  "$out" || fail=1
else
  echo "FAIL the module origin test does not build:"; grep -m3 'error:' $tmpdir/build.log; fail=1
fi
grep -q 'prefix(4)' $engine && { echo "FAIL a module's storage is told apart by only 4 bytes of the hash of its address"; fail=1 }
grep -q 'ModuleOrigin\.storage(moduleID:' $engine || { echo "FAIL module storage is named by ModuleOrigin.storage"; fail=1 }
awk '/func activate\(/,/^    }$/' $engine | grep -q 'forgetStorage(' || { echo "FAIL a module from another address that takes over an id starts without the old module's storage"; fail=1 }
awk '/func remove\(moduleID:/,/^    }$/' $engine | grep -q 'forgetStorage(' || { echo "FAIL removing a module deletes its storage"; fail=1 }
exit $fail

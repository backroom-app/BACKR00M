#!/bin/zsh
cd "${0:A:h}/../.."
app=$PWD/Backroom
fail=0
grep -q 'decode: { try StableJSON.decoder().decode(Value.self, from: $0) }' $app/Backend/SavedData/SavedFile.swift \
  || { echo "FAIL saved files read back with the same number rules they are written with"; fail=1 }
[[ $fail -eq 0 ]] && echo "ok: saved json numbers"
exit $fail

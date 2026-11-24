#!/bin/zsh
cd "${0:A:h}/../.."
out=${TMPDIR:-/tmp}/module-moves-test
swiftc -o "$out" AppleMusicReplica/Backend/Modules/ModuleMoves.swift scripts/tests/module-moves/main.swift 2>&1 || exit 1
"$out"

#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
app=$PWD/AppleMusicReplica
scripts=$app/Backend/Modules/ModuleHostScripts.swift
engine=$app/Backend/Modules/ModuleEngine.swift
out=$tmpdir/module-fetch-bridge-test
if ! swiftc -swift-version 6 -o "$out" $scripts scripts/tests/module-fetch-bridge/main.swift >$tmpdir/build.log 2>&1; then
  print -r -- "FAIL the module fetch bridge test does not build:"; grep -m5 'error:' $tmpdir/build.log; exit 1
fi
"$out" $tmpdir/replies.json || exit 1
if ! command -v node >/dev/null 2>&1; then
  print -r -- "module-fetch-bridge: JS half skipped, no node"; exit 0
fi
awk '/static let webPolyfills = #"""/ { on = 1; next } on && /^"""#/ { exit } on' $scripts > $tmpdir/polyfills.js
awk '/globalThis\.fetch = function/ { on = 1 } on { print } on && /^          };$/ { exit }' $engine > $tmpdir/fetch.js
[[ -s $tmpdir/polyfills.js && -s $tmpdir/fetch.js ]] || { print -r -- "FAIL the module fetch shim could not be found"; exit 1 }
node scripts/tests/module-fetch-bridge/check.js $tmpdir/polyfills.js $tmpdir/fetch.js $tmpdir/replies.json

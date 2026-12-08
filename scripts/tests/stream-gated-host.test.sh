#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
out=$tmpdir/stream-gated-host-test
fail=0
swiftc -o "$out" AppleMusicReplica/Backend/Support/AddressCheck.swift scripts/tests/stream-gated-host/main.swift 2>&1 || exit 1
"$out" || fail=1
app=$PWD/AppleMusicReplica
loader=$app/Backend/Playback/StreamAssetLoader.swift
grep -q 'AddressCheck.isWithin(url.host, $0)' $loader || { echo "FAIL gated stream hosts are matched by plain name ending, so evilgooglevideo.com counts"; fail=1 }
grep -q 'host.hasSuffix(\$0)' $loader && { echo "FAIL gated stream hosts still match any host ending in the same letters"; fail=1 }
exit $fail

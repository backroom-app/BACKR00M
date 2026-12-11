#!/bin/zsh
cd "${0:A:h}/../.."
fail=0
app=$PWD/Backroom
loader=$app/Backend/Playback/StreamAssetLoader.swift
grep -q 'AddressCheck.isWithin(url.host, $0)' $loader || { echo "FAIL gated stream hosts are matched by plain name ending, so evilgooglevideo.com counts"; fail=1 }
grep -q 'host.hasSuffix(\$0)' $loader && { echo "FAIL gated stream hosts still match any host ending in the same letters"; fail=1 }
exit $fail

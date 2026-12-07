#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
out=$tmpdir/flac-cut-short-test
swiftc -swift-version 6 -o "$out" AppleMusicReplica/Backend/AudioFiles/FLACTags.swift AppleMusicReplica/Backend/AudioFiles/FramedAudioCut.swift scripts/tests/flac-cut-short/main.swift 2>&1 || exit 1
SWIFT_BACKTRACE=enable=no "$out" 2>&1

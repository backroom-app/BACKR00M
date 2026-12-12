#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
steps=Backroom/Core/History/SessionPlaceSteps.swift
xcrun swiftc -o $tmpdir/check $steps scripts/tests/location-error-domain/main.swift > $tmpdir/build.log 2>&1 || {
  grep -m5 'error:' $tmpdir/build.log
  print "FAIL: SessionPlaceSteps and the Core Location check do not build together"
  exit 1
}
$tmpdir/check

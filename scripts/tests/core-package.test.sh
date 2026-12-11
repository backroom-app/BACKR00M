#!/bin/zsh
cd "${0:A:h}/../.."
command -v swift >/dev/null 2>&1 || exec scripts/skip-step.sh "core-package test: no swift, skipped"
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
mkdir -p $tmpdir/Backroom
cp Package.swift $tmpdir/ && cp -R Backroom/Core $tmpdir/Backroom/ || exit 1
for module in SwiftUI UIKit Combine AVFoundation; do
  print -r -- "import $module" > $tmpdir/Backroom/Core/ZZProbe.swift
  AMR_GUARD_ROOT=$tmpdir scripts/core-package.sh >/dev/null 2>&1 && { print "core-package let a Core file import $module"; exit 1 }
done
rm $tmpdir/Backroom/Core/ZZProbe.swift
AMR_GUARD_ROOT=$tmpdir scripts/core-package.sh || { print "core-package failed on an unchanged copy of Core"; exit 1 }

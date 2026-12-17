#!/bin/bash
# Regenerates the interface-only stubs (device + simulator) with Xcode 27 (Swift 6.4, iOS 27 SDK):
#   MediaCoreUI    Apple's private framework (symbols in MediaCoreUI.framework/MediaCoreUI.tbd, weak-linked)
#   SwiftUIPrivate SwiftUI types SwiftUICore exports but no SDK interface declares; they mangle as module
#                  SwiftUI (@_originallyDefinedIn), so they link to the real SwiftUI with no extra framework.
set -euo pipefail
cd "$(dirname "$0")"
T=$(mktemp -d)
for mod in MediaCoreUI SwiftUIPrivate _SwiftMedia_SwiftUI ObservationPrivate _AppIntents_SwiftUI; do
  M=$mod.framework/Modules/$mod.swiftmodule; mkdir -p $M
  # ObservationPrivate calls Observation API the iOS 27 SDK marks iOS 27 (iOS 26 ships it): build and
  # rebuild its interface without availability checks.
  extra=(); [ $mod = ObservationPrivate ] && extra=(-Xfrontend -disable-availability-checking)
  for p in "iphoneos:arm64-apple-ios26.0:arm64-apple-ios" "iphonesimulator:arm64-apple-ios26.0-simulator:arm64-apple-ios-simulator"; do
    IFS=: read sdk tgt name <<<"$p"
    taskpolicy -b xcrun swiftc -sdk "$(xcrun --sdk $sdk --show-sdk-path)" -target $tgt -module-name $mod \
      -language-mode 5 ${extra[@]+"${extra[@]}"} -enable-library-evolution -emit-module -emit-module-path "$T/$mod-$name.swiftmodule" \
      -emit-module-interface-path $M/$name.swiftinterface $mod.stub.swift
    [ $mod != ObservationPrivate ] || sed -i '' 's|^// swift-module-flags: |// swift-module-flags: -disable-availability-checking |' $M/$name.swiftinterface $M/$name.private.swiftinterface
  done
done
# $T (scratch swiftmodules) is left for the OS to clear; this script never deletes.

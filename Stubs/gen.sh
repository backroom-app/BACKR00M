#!/bin/bash
# Regenerates the interface-only stubs (device + simulator):
#   MediaCoreUI    Apple's private framework (symbols in MediaCoreUI.framework/MediaCoreUI.tbd, weak-linked)
#   SwiftUIPrivate SwiftUI types SwiftUICore exports but no SDK interface declares; they mangle as module
#                  SwiftUI (@_originallyDefinedIn), so they link to the real SwiftUI with no extra framework.
#   _SwiftMedia_SwiftUI  Apple's private iOS 27 framework (symbols in _SwiftMedia_SwiftUI.framework/_SwiftMedia_SwiftUI.tbd, weak-linked)
set -euo pipefail
cd "$(dirname "$0")"
T=$(mktemp -d)
for mod in MediaCoreUI SwiftUIPrivate _SwiftMedia_SwiftUI ObservationPrivate _AppIntents_SwiftUI; do
  M=$mod.framework/Modules/$mod.swiftmodule; mkdir -p $M
  for p in "iphoneos:arm64-apple-ios26.0:arm64-apple-ios" "iphonesimulator:arm64-apple-ios26.0-simulator:arm64-apple-ios-simulator"; do
    IFS=: read sdk tgt name <<<"$p"
    taskpolicy -b xcrun swiftc -sdk "$(xcrun --sdk $sdk --show-sdk-path)" -target $tgt -module-name $mod \
      -enable-library-evolution -emit-module -emit-module-path "$T/$mod-$name.swiftmodule" \
      -emit-module-interface-path $M/$name.swiftinterface $mod.stub.swift
  done
done
# $T (scratch swiftmodules) is left for the OS to clear; this script never deletes.

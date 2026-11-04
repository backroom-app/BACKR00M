#!/bin/bash
# Regenerates the interface-only MediaCoreUI stub (device + simulator).
set -euo pipefail
cd "$(dirname "$0")"
M=MediaCoreUI.framework/Modules/MediaCoreUI.swiftmodule; mkdir -p $M; T=$(mktemp -d)
for p in "iphoneos:arm64-apple-ios26.0:arm64-apple-ios" "iphonesimulator:arm64-apple-ios26.0-simulator:arm64-apple-ios-simulator"; do
  IFS=: read sdk tgt name <<<"$p"
  taskpolicy -b xcrun swiftc -sdk "$(xcrun --sdk $sdk --show-sdk-path)" -target $tgt -module-name MediaCoreUI \
    -enable-library-evolution -emit-module -emit-module-path "$T/$name.swiftmodule" \
    -emit-module-interface-path $M/$name.swiftinterface MediaCoreUI.stub.swift
done
# $T (scratch swiftmodules) is left for the OS to clear; this script never deletes.

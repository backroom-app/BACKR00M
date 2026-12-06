#!/bin/bash
# Make the Metal toolchain usable before a build starts.
#
# WHY THIS EXISTS
# On Xcode 26 the Metal toolchain is NOT inside Xcode.app. It is a MobileAsset
# shipped as a read-only disk image, mounted at
#     ~/Library/Developer/DVTDownloads/MetalToolchain/mounts/<asset-hash>
# When it is not mounted, xcodebuild aborts on the FIRST .metal file with
#     error: cannot execute tool 'metal' due to missing Metal Toolchain;
#            use: xcodebuild -downloadComponent MetalToolchain
# Two things make that hard to diagnose:
#   1. It fails CompileMetalFile, so it reads like the shader source is broken.
#   2. The suggested 2.4 GB re-download is usually wrong: the component is
#      installed and is the correct build for this Xcode, so the real problem is
#      that the image is not attached.
# Verified pairing on this machine:
#   Xcode 26.3 (17C529) -> asset build 17C7003j, per
#   ~/Library/Developer/Xcode/XcodeToMetalToolchainIndexMapping.plist; image at
#   /System/Library/AssetsV2/com_apple_MobileAsset_MetalToolchain/
#   058e1b31129b642e40598a87b55aa54b2a29e538.asset/AssetData/Restore/022-21521-014.dmg
#
# MECHANISM (measured on this machine, 2026-09-15)
#   - xcodebuild's Metal preflight does NOT lazy-mount the asset. With the image
#     detached the build fails immediately, and the mount only appears afterwards
#     -- too late for that build. That is what produces the confusing message.
#   - `xcrun` / the metal driver DO lazy-mount it: the first `metal` invocation
#     after a detach re-attaches the image and then compiles normally.
#   A/B on the same touched .metal file, nothing else changed:
#       image detached, build directly  -> BUILD FAILED (the error above)
#       guard first, then same build    -> ** BUILD SUCCEEDED **
#   So the guard fixes this by touching the toolchain once, before xcodebuild's
#   preflight runs.
#
# WHY THE PROBE COMPILES A FILE
# `xcrun --find metal` is not a reliable check: with the image detached it still
# prints the path and exits 0, so "found" does not mean "can compile". The probe
# compiles an actual kernel with the same tool and SDK the app's shaders use, and
# its side effect is exactly the mount that xcodebuild's preflight needs.
#
# Idempotent; safe before every build. Non-zero exit only if the toolchain
# genuinely cannot be made usable.

set -u
say() { printf '[metal-toolchain] %s\n' "$*"; }
[ "${AMR_SKIP_METAL:-0}" = "1" ] && { say "skipped (AMR_SKIP_METAL=1)"; exit 0; }

PROBE_DIR=""
cleanup() { [ -n "$PROBE_DIR" ] && rm -rf "$PROBE_DIR"; }
trap cleanup EXIT

# Compile a trivial kernel. This is the real test: it is the same tool, SDK and
# target family the app's shaders go through.
probe() {
  PROBE_DIR=$(mktemp -d) || return 1
  cat > "$PROBE_DIR/probe.metal" <<'METAL'
#include <metal_stdlib>
using namespace metal;
kernel void probe(device float *o [[buffer(0)]], uint i [[thread_position_in_grid]]) {
    o[i] = 1.0;
}
METAL
  xcrun -sdk iphoneos metal -c "$PROBE_DIR/probe.metal" -o "$PROBE_DIR/probe.air" >/dev/null 2>&1 &
  pid=$!
  (
    left=${AMR_METAL_PROBE_SECONDS:-120}
    while kill -0 "$pid" 2>/dev/null; do
      [ "$left" -le 0 ] && { kill -9 "$pid" 2>/dev/null; exit 0; }
      sleep 1; left=$((left - 1))
    done
  ) >/dev/null 2>&1 &
  watch=$!
  wait "$pid" 2>/dev/null; rc=$?
  kill "$watch" 2>/dev/null; wait "$watch" 2>/dev/null
  [ "$rc" -ge 128 ] && rc=124
  rm -rf "$PROBE_DIR"; PROBE_DIR=""
  return $rc
}

probe; rc=$?
[ $rc -eq 0 ] && { say "OK — the metal toolchain compiles a trivial kernel"; exit 0; }
[ $rc -eq 124 ] && { say "metal probe hung for ${AMR_METAL_PROBE_SECONDS:-120}s (REMOTE-DEV-LOOP.md 3.4); not blocking, a real Metal problem shows as a build error"; exit 0; }

say "metal cannot compile a trivial kernel; checking the asset image"

MOUNTS="$HOME/Library/Developer/DVTDownloads/MetalToolchain/mounts"
ASSETS=/System/Library/AssetsV2/com_apple_MobileAsset_MetalToolchain

# 1. Move aside empty leftover mount dirs (<hash>_1 ...) left behind by a failed
#    re-mount, so nothing shadows the real mount point. Renamed, never deleted.
if [ -d "$MOUNTS" ]; then
  for d in "$MOUNTS"/*_*; do
    [ -d "$d" ] || continue
    if [ -z "$(ls -A "$d" 2>/dev/null)" ]; then
      mv "$d" "${d}.stale.$$" 2>/dev/null && say "moved aside empty leftover $(basename "$d")"
    fi
  done
fi

# 2. Attach the installed asset image at the mount point Xcode expects.
dmg=$(find "$ASSETS" -name '*.dmg' 2>/dev/null | head -n 1)
if [ -n "$dmg" ]; then
  # .../<hash>.asset/AssetData/Restore/<file>.dmg  ->  <hash>
  hash=$(basename "$(dirname "$(dirname "$(dirname "$dmg")")")" .asset)
  mp="$MOUNTS/$hash"
  mkdir -p "$mp"
  if [ -z "$(ls -A "$mp" 2>/dev/null)" ]; then
    say "attaching $(basename "$dmg") at $mp"
    hdiutil attach -readonly -nobrowse -mountpoint "$mp" "$dmg" >/dev/null 2>&1 \
      || hdiutil attach -readonly -nobrowse "$dmg" >/dev/null 2>&1 \
      || say "attach failed"
  else
    say "$mp is non-empty already; not re-attaching"
  fi
else
  say "no MetalToolchain asset image found under $ASSETS"
fi

if probe; then
  say "OK after re-attach — metal compiles"
  exit 0
fi

# 3. Last resort only: let Xcode fetch the component.
say "still failing — asking Xcode to download the component (~2.4 GB)"
xcodebuild -downloadComponent MetalToolchain >/dev/null 2>&1 || true

if probe; then
  say "OK after download — metal compiles"
  exit 0
fi

say "FAILED — the Metal toolchain cannot compile; .metal files will not build" >&2
exit 1

#!/usr/bin/env bash
# Rebuilds the reverse-engineering workspace for the Music.app Now Playing port on Linux
# (no Mac needed): iOS 27.0.1 (24A446) for iPhone 13 (iPhone14,5), its dyld shared cache,
# Music.app, Ghidra 12.2 + JDK 25, and swift-demangle.
#
#   scripts/reverse/setup.sh [WORK_DIR]      (default: ~/reverse-work, about 45 GB at peak)
#
# Every step is skipped when its output already exists, so the script can be run again.
set -euo pipefail

WORK=${1:-$HOME/reverse-work}
HERE=$(cd "$(dirname "$0")" && pwd)
IPSW_URL='https://updates.cdn-apple.com/2026FallFCS/90c4b7bf-5459-4bc4-9699-76de783e3f74/iPhone14,5_27.0.1_24A446_Restore.ipsw'
IPSW_NAME='iPhone14,5_27.0.1_24A446_Restore.ipsw'
SYSTEM_OS_AEA='043-70208-711.dmg.aea'   # cryptex holding the dyld shared cache
ROOT_FS_AEA='043-69323-664.dmg.aea'     # root file system holding /private/var/staged_system_apps/Music.app
GHIDRA_URL='https://sourceforge.net/projects/ghidra.mirror/files/Ghidra_12.2_build/ghidra_12.2_PUBLIC_20261016.zip/download'
JDK_URL='https://api.adoptium.net/v3/binary/latest/25/ga/linux/x64/jdk/hotspot/normal/eclipse'
SWIFT_URL='https://download.swift.org/swift-6.2.3-release/ubuntu2404/swift-6.2.3-RELEASE/swift-6.2.3-RELEASE-ubuntu24.04.tar.gz'

mkdir -p "$WORK"/{tools,bin,dsc,apps,ghidra-proj}
cd "$WORK"
export GOBIN="$WORK/bin" PATH="$WORK/bin:$PATH"

step() { printf '\n== %s\n' "$*"; }

step "ipsw tool (built from source; needs Go and a C compiler)"
[ -x bin/ipsw ] || CGO_ENABLED=1 go install github.com/blacktop/ipsw/cmd/ipsw@master

step "apfsx: reads files out of an APFS image without mounting (go-apfs plus one fix)"
if [ ! -x bin/apfsx ]; then
  B=$(mktemp -d); cp "$HERE/apfsx/main.go" "$B/"
  (cd "$B" && go mod init apfsx >/dev/null 2>&1 && go get github.com/blacktop/go-apfs@v1.0.37 >/dev/null 2>&1 \
     && cp -r "$(go env GOMODCACHE)/github.com/blacktop/go-apfs@v1.0.37" go-apfs && chmod -R u+w go-apfs \
     && (cd go-apfs && patch -p1 < "$HERE/apfsx/decmpfs-stream.patch") \
     && go mod edit -replace github.com/blacktop/go-apfs=./go-apfs && CGO_ENABLED=1 go build -o "$WORK/bin/apfsx" .)
fi

step "iOS 27.0.1 (24A446) for iPhone 13, about 11 GB"
[ -f "$IPSW_NAME" ] || curl -sSL -C - -o "$IPSW_NAME" "$IPSW_URL"

step "dyld shared cache (SystemOS cryptex)"
if [ ! -f dsc/dyld_shared_cache_arm64e ]; then
  T=$(mktemp -d -p "$WORK")
  unzip -o -q "$IPSW_NAME" "$SYSTEM_OS_AEA" -d "$T"
  ipsw fw aea -o "$T" "$T/$SYSTEM_OS_AEA"     # the key comes from Apple's key server
  apfsx cp "$T/${SYSTEM_OS_AEA%.aea}" /System/Library/Caches/com.apple.dyld dsc
  rm -rf "$T"
fi

step "Music.app (root file system)"
if [ ! -f apps/Music.app/Music ]; then
  T=$(mktemp -d -p "$WORK")
  unzip -o -q "$IPSW_NAME" "$ROOT_FS_AEA" -d "$T"
  ipsw fw aea -o "$T" "$T/$ROOT_FS_AEA"
  rm -f "$T/$ROOT_FS_AEA"
  apfsx cp "$T/${ROOT_FS_AEA%.aea}" /private/var/staged_system_apps/Music.app apps/Music.app
  rm -rf "$T"
fi

step "JDK 25 (Ghidra 12.2 needs it)"
if ! ls -d tools/jdk-25* >/dev/null 2>&1; then
  curl -sSL -o tools/jdk.tgz "$JDK_URL" && tar xzf tools/jdk.tgz -C tools && rm tools/jdk.tgz
fi

step "Ghidra 12.2 (SourceForge mirror of the GitHub release)"
if [ ! -d tools/ghidra_12.2_PUBLIC ]; then
  curl -sSL -o tools/ghidra.zip "$GHIDRA_URL" && unzip -q tools/ghidra.zip -d tools && rm tools/ghidra.zip
fi

step "swift-demangle (Swift 6.2.3 toolchain for Linux)"
if ! ls -d tools/swift-6.2.3-* >/dev/null 2>&1; then
  curl -sSL -o tools/swift.tgz "$SWIFT_URL" && tar xzf tools/swift.tgz -C tools && rm tools/swift.tgz
fi

cat <<EOF

Done. Next:
  scripts/reverse/analyze.sh $WORK      # Ghidra analysis of Music.app (an hour or more)
EOF

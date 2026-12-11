#!/bin/sh
set -eu
swiftlint_version=0.65.1
swiftlint_sha=caeed6f4a679c35539ffaf124f6c4ab4a8416917f7d8796279dc52b74026059d
deno_version=2.9.9
deno_sha=96d071a7efe3104f3aab665ea4cfd7be8268a9b0e1ecdb4648b0108da91dd909
node_version=22.23.5
node_sha=cdeb8670a0c81f51b4dc4ac61919f9b1ad917b304bf8221eb939570663d240f8
bin=/usr/local/bin

export DEBIAN_FRONTEND=noninteractive
apt-get update -q
apt-get install -y -q --no-install-recommends ca-certificates curl unzip xz-utils git perl zsh rsync \
  python3 python3-cryptography openssl postgresql util-linux

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
fetch() {
  curl -fsSL -o "$work/$3" "$1"
  echo "$2  $work/$3" | sha256sum -c -
}

if [ "$(swiftlint version 2>/dev/null)" != "$swiftlint_version" ]; then
  fetch "https://github.com/realm/SwiftLint/releases/download/$swiftlint_version/swiftlint_linux_amd64.zip" "$swiftlint_sha" swiftlint.zip
  unzip -o -q "$work/swiftlint.zip" swiftlint -d "$bin"
fi
if [ "$(deno --version 2>/dev/null | head -1 | cut -d' ' -f2)" != "$deno_version" ]; then
  fetch "https://github.com/denoland/deno/releases/download/v$deno_version/deno-x86_64-unknown-linux-gnu.zip" "$deno_sha" deno.zip
  unzip -o -q "$work/deno.zip" deno -d "$bin"
fi
if [ "$(node --version 2>/dev/null)" != "v$node_version" ]; then
  fetch "https://nodejs.org/dist/v$node_version/node-v$node_version-linux-x64.tar.xz" "$node_sha" node.tar.xz
  tar -xJf "$work/node.tar.xz" -C /usr/local --strip-components=1 "node-v$node_version-linux-x64/bin" "node-v$node_version-linux-x64/lib"
fi
swiftlint version
deno --version | head -1
node --version

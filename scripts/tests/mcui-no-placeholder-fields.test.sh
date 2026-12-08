#!/bin/sh
cd "$(dirname "$0")/../.." || exit 1
t=$(mktemp -d)
trap 'rm -rf "$t"' EXIT
printf '%s\n' '    var f_0x7b8: AnyCancellable?' > "$t/Bad.swift"
scripts/mcui-no-placeholder-fields.sh "$t" >/dev/null && { echo "placeholder field guard missed f_0x7b8"; exit 1; }
printf '%s\n' '    var videoFullscreenObserver: AnyCancellable?' > "$t/Bad.swift"
scripts/mcui-no-placeholder-fields.sh "$t" >/dev/null || { echo "placeholder field guard flagged a real name"; exit 1; }
exit 0

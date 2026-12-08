#!/bin/sh
root="${1:-$(dirname "$0")/../AppleMusicReplica}"
hits=$(grep -rnE 'ExplicitBadge\(|Text\("E"\)|"e\.square' "$root" --include='*.swift' | grep -vE '/M[C]UI/|/Shared/ExplicitBadge\.swift:')
[ -z "$hits" ] || { echo "The E / C badge comes only from ExplicitBadge.song / .list / .nowPlaying (Views/Shared/ExplicitBadge.swift), so a cleaned song shows C everywhere:"; echo "$hits"; exit 1; }

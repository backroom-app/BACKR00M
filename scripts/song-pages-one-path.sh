#!/bin/sh
root="${1:-$(dirname "$0")/../AppleMusicReplica}"
hits=$(grep -rn 'scrollTargetBehavior(\.paging)' "$root" --include='*.swift' | grep -v '/MCUI/' | grep -v '/SongPages.swift:')
[ -z "$hits" ] || { echo "Sideways pages of song rows (Top Songs, Library Songs) come only from SongPages:"; echo "$hits"; exit 1; }

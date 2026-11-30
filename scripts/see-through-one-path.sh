#!/bin/sh
root="${1:-$(dirname "$0")/../AppleMusicReplica}"
hits=$(grep -rn '\.blendMode(\.plusLighter)' "$root" --include='AlbumDetailView.swift')
[ -z "$hits" ] || { echo "See-through album page text and icons use .seeThrough(color), not foregroundStyle + blendMode:"; echo "$hits"; exit 1; }

#!/bin/zsh
cd "${0:A:h}/.."
file=AppleMusicReplica/Views/Settings/Chroma/LibraryPreviewCard.swift
body=$(sed -n '/^struct LibrarySettingPreview: View {/,/^}/p' "$file")
if ! print -r -- "$body" | grep -q '\.listRowSeparator(\.hidden, edges: \.bottom)'; then
  print -r -- "A settings preview must hide the divider under it (.listRowSeparator(.hidden, edges: .bottom)) in $file"; exit 1
fi

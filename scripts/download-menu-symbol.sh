#!/bin/zsh
cd "${0:A:h}/.."
hits=$(grep -rnE '(systemImage|[^(]icon:|UIImage(\.icon)?\(systemName)[^)]*arrow\.down\.circle' AppleMusicReplica --include='*.swift')
if [[ -n "$hits" ]]; then
  print -r -- "Download menu items use DownloadMenuSymbol.name, never the circle arrow:"; print -r -- "$hits"; exit 1
fi

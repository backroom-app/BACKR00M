#!/bin/zsh
cd "${0:A:h}/.."
hits=$(grep -rnE '(^|[^A-Za-z])Button\("Delete All Permanently"' AppleMusicReplica --include='*.swift')
if [[ -n "$hits" ]]; then
  print -r -- "Delete All Permanently floats via floatingUniversalButton, never an inline Button:"; print -r -- "$hits"; exit 1
fi

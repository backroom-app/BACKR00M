#!/bin/zsh
cd "${0:A:h}/.."
hits=$(grep -rn 'frame(width: 22, height: 21' AppleMusicReplica --include='*.swift' | grep -v 'Views/Shared/ToolbarChrome.swift')
if [[ -n "$hits" ]]; then
  print -r -- "Header trailing icons use HeaderTrailingIcon (ToolbarChrome.swift), never an inline 22x21 frame:"; print -r -- "$hits"; exit 1
fi

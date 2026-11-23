#!/bin/zsh
cd "${0:A:h}/.."
hits=$(find AppleMusicReplica -name '*.swift' -exec perl -0777 -ne 'print "$ARGV\n" if /Button\s*\{[^{}]*\}\s*label:\s*\{\s*Label\("Delete"/' {} +)
if [[ -n "$hits" ]]; then
  print -r -- "Delete buttons use Button(role: .destructive) so they are red with a trash icon:"; print -r -- "$hits"; exit 1
fi

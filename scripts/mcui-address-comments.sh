#!/bin/zsh
cd "${0:A:h}/.."
bad=$(git diff HEAD -U0 -- AppleMusicReplica/Views/MCUI | grep -E '^\+[^+]' | grep -E '//' \
  | grep -vE '//\s*(UNREAD\s+)?0x[0-9a-f]+(\s*(\.\.|,|-)\s*0x[0-9a-f]+)*\s*$')
[[ -z "$bad" ]] && exit 0
print -r -- "Ported code may only carry address comments (// 0x...):"; print -r -- "$bad"; exit 1

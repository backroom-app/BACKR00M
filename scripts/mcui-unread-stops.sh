#!/bin/zsh
cd "${0:A:h}/.."
bad=$(git diff HEAD -U0 -- AppleMusicReplica/Views/MCUI | grep -E '^\+[^+]' \
  | grep -E 'func unread_[A-Za-z0-9_]+.*\{.*\}' | grep -v 'fatalError(')
[[ -z "$bad" ]] && exit 0
print -r -- "An unread_ placeholder must stop with fatalError(\"UNREAD 0x...\"), never return a stand-in value:"; print -r -- "$bad"; exit 1

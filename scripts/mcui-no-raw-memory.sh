#!/bin/zsh
cd "${0:A:h}/.."
bad=$(git diff HEAD -U0 -- AppleMusicReplica/Views/MCUI | grep -E '^\+[^+]' \
  | grep -E 'RawPtr|Unsafe(Mutable)?RawPointer|fromByteOffset|storeBytes|\bswift_[a-zA-Z]+\(|\bx(1[9]|2[0-9])\b')
[[ -z "$bad" ]] && exit 0
print -r -- "Port Apple's Swift, not its memory layout: no raw pointers, byte offsets, runtime calls or register names. Use unread_<addr>(...) for what you can't prove:"; print -r -- "$bad"; exit 1

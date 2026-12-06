#!/bin/zsh
cd "${AMR_GUARD_ROOT:-${0:A:h}/..}" || exit 1
dir=${1:-AppleMusicReplica/Views/MCUI}
[[ -d $dir ]] || { print -r -- "$dir is gone; point this guard at where the Now Playing port moved"; exit 1 }
bad=$(grep -rnE 'RawPtr|Unsafe(Mutable)?RawPointer|fromByteOffset|storeBytes|\bswift_[a-zA-Z]+\(|\bx(1[9]|2[0-9])\b' "$dir" --include='*.swift')
[[ -z "$bad" ]] && exit 0
print -r -- "Port Apple's Swift, not its memory layout: no raw pointers, byte offsets, runtime calls or register names. Use unread_<addr>(...) for what you can't prove:"; print -r -- "$bad"; exit 1

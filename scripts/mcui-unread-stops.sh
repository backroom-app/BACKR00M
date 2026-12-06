#!/bin/zsh
cd "${AMR_GUARD_ROOT:-${0:A:h}/..}" || exit 1
dir=${1:-AppleMusicReplica/Views/MCUI}
[[ -d $dir ]] || { print -r -- "$dir is gone; point this guard at where the Now Playing port moved"; exit 1 }
bad=$(grep -rnE 'func unread_[A-Za-z0-9_]+.*\{.*\}' "$dir" --include='*.swift' | grep -v 'fatalError(')
[[ -z "$bad" ]] && exit 0
print -r -- "An unread_ placeholder must stop with fatalError(\"UNREAD 0x...\"), never return a stand-in value:"; print -r -- "$bad"; exit 1

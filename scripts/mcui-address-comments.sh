#!/bin/zsh
cd "${AMR_GUARD_ROOT:-${0:A:h}/..}" || exit 1
dir=${1:-AppleMusicReplica/Views/MCUI}
[[ -d $dir ]] || { print -r -- "$dir is gone; point this guard at where the Now Playing port moved"; exit 1 }
bad=$(grep -rnE '(^|[^:])//' "$dir" --include='*.swift' \
  | grep -vE '//\s*(UNREAD\s+)?0x[0-9a-f]+(\s*(\.\.|,|-)\s*0x[0-9a-f]+)*\s*$')
[[ -z "$bad" ]] && exit 0
print -r -- "Ported code may only carry address comments (// 0x...):"; print -r -- "$bad"; exit 1

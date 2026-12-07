#!/bin/zsh
cd "${0:A:h}/../.."
app=AppleMusicReplica
fail=0
item=$(awk '/func mediaItem\(_ track: Track/,/^    }$/' $app/Backend/Create/CreateService.swift)
[[ -n $item ]] || { echo "FAIL CreateService.mediaItem(_:dropTitle:) not found (moved?)"; exit 1 }
print -r -- "$item" | grep -q 'duration: SongLength\.usable(track\.duration_s)' \
  || { echo "FAIL a Create track's saved length reaches the app without SongLength.usable"; fail=1 }
hits=$(grep -rn '\.duration_s' $app --include='*.swift' | grep -v 'SongLength\.usable(track\.duration_s)')
[[ -z $hits ]] || { echo "FAIL a Create track's saved length is read without SongLength.usable:"; print -r -- "$hits"; fail=1 }
exit $fail

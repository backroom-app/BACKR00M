#!/bin/zsh
cd "${AMR_GUARD_ROOT:-${0:A:h}/..}"
hits=$(grep -rnE 'count: [^,]*count, first: [^,]*\.first\?\.id, last: [^,]*\.last\?\.id|struct [A-Za-z]*Stamp\b' AppleMusicReplica --include='*.swift')
if [[ -n "$hits" ]]; then
  print -r -- "Did-the-list-change checks use VersionedMemo with a version the source bumps, not count + first id + last id:"
  print -r -- "$hits"; exit 1
fi

#!/bin/zsh
cd "${AMR_GUARD_ROOT:-${0:A:h}/..}"
named=(AppleMusicReplica/Views/Stats/RadioView.swift AppleMusicReplica/Views/Shared/ShareKit.swift)
for f in $named; do [[ -f $f ]] || { print -r -- "share-text-one-path: $f is gone; point this guard at where its share code moved"; exit 1 }; done
hits=$({
  grep -rnE 'ShareKit\.present\(\["|return "[^"]*\\\([^)]*\) — \\\(' AppleMusicReplica --include='*.swift' | grep -v '/MCUI/' | grep -v '^AppleMusicReplica/Backend/Settings/ModSettings.swift:'
  grep -rnE '"[^"]*\\\([^)]*title\) — \\\([^)]*artist' "${named[@]}"
})
if [[ -n "$hits" ]]; then
  print -r -- "Shared text comes only from ShareText.card / ShareText.album:"; print -r -- "$hits"; exit 1
fi

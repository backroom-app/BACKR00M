#!/bin/zsh
cd "${AMR_GUARD_ROOT:-${0:A:h}/..}"
hits=$(grep -rnE 'ShareKit\.present\(\["|return "[^"]*\\\([^)]*\) — \\\(' AppleMusicReplica --include='*.swift' | grep -v '/MCUI/' | grep -v '^AppleMusicReplica/Backend/Settings/ModSettings.swift:')
hits+=$(grep -rnE '"[^"]*\\\([^)]*title\) — \\\([^)]*artist' AppleMusicReplica/Views/Stats/RadioView.swift AppleMusicReplica/Views/Shared/ShareKit.swift)
if [[ -n "$hits" ]]; then
  print -r -- "Shared text comes only from ShareText.card / ShareText.album:"; print -r -- "$hits"; exit 1
fi

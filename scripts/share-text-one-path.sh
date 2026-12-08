#!/bin/zsh
cd "${AMR_GUARD_ROOT:-${0:A:h}/..}"
named=(Backroom/Views/Stats/RadioView.swift Backroom/Views/Shared/ShareKit.swift)
for f in $named; do [[ -f $f ]] || { print -r -- "share-text-one-path: $f is gone; point this guard at where its share code moved"; exit 1 }; done
hits=$({
  grep -rnE 'ShareKit\.present\(\["|return "[^"]*\\\([^)]*\) — \\\(' Backroom --include='*.swift' | grep -v '/MCUI/' | grep -v '^Backroom/Backend/Settings/ModSettings.swift:'
  grep -rnE '"[^"]*\\\([^)]*title\) — \\\([^)]*artist' "${named[@]}"
})
if [[ -n "$hits" ]]; then
  print -r -- "Shared text comes only from ShareText.card / ShareText.album:"; print -r -- "$hits"; exit 1
fi

#!/bin/zsh
cd "${0:A:h}/.."
dir=${1:-scripts/tests}
app='(\$PWD/|\$repo/|\$root/)?AppleMusicReplica/'
hits=$(grep -rnE --include='*.sh' \
  -e "^[[:space:]]*[A-Za-z_]+=[\"']?$app" \
  -e ">>?[[:space:]]*[\"']?$app" \
  -e "(touch|tee|rm|mv|sed -i( '')?|mkdir|install)[[:space:]]+(.*[[:space:]])?[\"']?$app" \
  -e "cp[[:space:]].*[[:space:]][\"']?${app}[^[:space:]]*[\"']?[[:space:]]*(;|&&|\|\||$)" \
  "$dir")
if [[ -n "$hits" ]]; then
  print -r -- "Guard tests never write into AppleMusicReplica/ (phone builds pick the files up); plant probes in the copy from scripts/tests/lib/probe-tree.sh:"; print -r -- "$hits"; exit 1
fi

#!/bin/sh
: "${GITHUB_REPOSITORY:?}" "${GITHUB_REF_NAME:?}" "${GH_TOKEN:?}"
url="${GITHUB_API_URL:-https://api.github.com}/repos/$GITHUB_REPOSITORY/actions/workflows/gate.yml/runs?branch=$GITHUB_REF_NAME&status=success&per_page=50"
shas=$(curl -fsSL -H "Authorization: Bearer $GH_TOKEN" -H "Accept: application/vnd.github+json" "$url" \
  | python3 -c 'import json, sys; [print(r["head_sha"]) for r in json.load(sys.stdin)["workflow_runs"]]') || exit 1
for sha in $shas; do
  if git merge-base --is-ancestor "$sha" HEAD 2>/dev/null; then
    echo "AMR_TDD_SINCE=$sha"
    exit 0
  fi
done
echo "AMR_TDD_SINCE=0000000000000000000000000000000000000000"

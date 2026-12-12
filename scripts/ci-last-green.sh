#!/bin/sh
: "${GITHUB_REPOSITORY:?}" "${GH_TOKEN:?}"
url="${GITHUB_API_URL:-https://api.github.com}/repos/$GITHUB_REPOSITORY/actions/workflows/gate.yml/runs?status=success&per_page=100"
if ! body=$(curl -fsSL -H "Authorization: Bearer $GH_TOKEN" -H "Accept: application/vnd.github+json" "$url" 2>&1); then
  echo "ci-last-green: GitHub did not list the green Gate runs, so the test-first check cannot know where to start: $body" >&2
  exit 1
fi
if ! shas=$(printf '%s' "$body" | python3 -c 'import json, sys; [print(r["head_sha"]) for r in json.load(sys.stdin)["workflow_runs"]]' 2>&1); then
  echo "ci-last-green: GitHub's answer was not a list of runs: $shas" >&2
  exit 1
fi
green=
for sha in $(printf '%s\n' $shas | sort -u); do
  git cat-file -e "$sha^{commit}" 2>/dev/null && green="$green $sha"
done
if [ -z "$green" ]; then
  echo "ci-last-green: none of the last 100 green Gate runs is a commit in this clone, so the test-first check has no start point" >&2
  exit 1
fi
echo "AMR_TDD_GREEN=${green# }"

#!/bin/sh
: "${GITHUB_REPOSITORY:?}" "${GH_TOKEN:?}"
url="${GITHUB_API_URL:-https://api.github.com}/repos/$GITHUB_REPOSITORY/actions/workflows/gate.yml/runs?status=success&per_page=100"
if ! body=$(curl -fsSL --max-time "${AMR_GITHUB_SECONDS:-30}" -H "Authorization: Bearer $GH_TOKEN" -H "Accept: application/vnd.github+json" "$url" 2>&1); then
  echo "ci-last-green: GitHub did not list the green Gate runs ($body), so the test-first check cannot know where to start. Re-run the job." >&2
  exit 1
fi
if ! shas=$(printf '%s' "$body" | python3 -c 'import json, sys; [print(r["head_sha"]) for r in json.load(sys.stdin)["workflow_runs"]]' 2>&1); then
  echo "ci-last-green: GitHub's answer was not a list of runs ($shas). Re-run the job." >&2
  exit 1
fi
listed=0
green=
for sha in $(printf '%s\n' $shas | sort -u); do
  listed=$((listed + 1))
  printf '%s' "$sha" | grep -qxE '[0-9a-f]{40}' || continue
  git cat-file -e "$sha^{commit}" 2>/dev/null && green="$green $sha"
done
extra="${AMR_GREEN_EXTRA:-.tdd/green-extra}"
if [ -f "$extra" ]; then
  for sha in $(sed 's/#.*//' "$extra"); do
    printf '%s' "$sha" | grep -qxE '[0-9a-f]{40}' || continue
    git cat-file -e "$sha^{commit}" 2>/dev/null && green="$green $sha"
  done
fi
start=
if [ -n "${AMR_TDD_START:-}" ] && printf '%s' "$AMR_TDD_START" | grep -qxE '[0-9a-f]{40}' && git cat-file -e "$AMR_TDD_START^{commit}" 2>/dev/null; then
  start=$AMR_TDD_START
fi
if [ -n "$green" ]; then
  [ -n "$start" ] && green="$green $start"
  echo "AMR_TDD_GREEN=${green# }"
  exit 0
fi
if [ -n "${AMR_TDD_START:-}" ] && printf '%s' "$AMR_TDD_START" | grep -qxE '[0-9a-f]{40}' && git cat-file -e "$AMR_TDD_START^{commit}" 2>/dev/null; then
  echo "ci-last-green: no green Gate run is a commit in this clone; starting from the repository variable AMR_TDD_START ($AMR_TDD_START)" >&2
  echo "AMR_TDD_GREEN=$AMR_TDD_START"
  exit 0
fi
if [ "$listed" -eq 0 ]; then
  echo "ci-last-green: no Gate run has passed yet, so the test-first check has no start point. Set the repository variable AMR_TDD_START to the full id of the commit to check from." >&2
else
  echo "ci-last-green: none of the $listed green Gate runs GitHub listed is a commit in this clone, so the test-first check has no start point. Set the repository variable AMR_TDD_START to the full id of the commit to check from." >&2
fi
exit 1

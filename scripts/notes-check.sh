#!/bin/bash
cd "$(dirname "$0")/.." || exit 1
rev="${1:-}"
fail=0

start=$(sed -n 's/^Start here: `\(.*\)`.*/\1/p' CLAUDE.md)
[ -n "$start" ] || { echo "notes-check: CLAUDE.md must have a line 'Start here: \`<hand-off file>\`'"; exit 1; }

hits=$(git grep -l -i -E 'read (this )?first|read before (doing|touching|anything)' $rev -- '*.md' ':!Packages' ':!docs/mcui-notes/wave*' ':!docs/ponytail' ':!re' | sed "s|^$rev:||" | grep -v -x -F "$start")
if [ -n "$hits" ]; then
  echo "notes-check: only $start (named in CLAUDE.md 'Start here') may tell an agent to read it first. Remove 'read first' from:"
  echo "$hits" | sed 's/^/  /'
  fail=1
fi

old=$(git grep -n -F 'music.replica' $rev -- '*.md' ':!Packages' | grep -v -F 'com.thirdparty.musicreplica')
if [ -n "$old" ]; then
  echo "notes-check: 'music.replica' is the old bundle id. Debug is com.thirdparty.musicreplica, Release is backroom.backroom.backroom (project.yml):"
  echo "$old" | sed 's/^/  /'
  fail=1
fi

for f in $(git grep -l -E '(^|[;&|(]|\$\()[[:space:]]*(xcrun[[:space:]]+)?xcodebuild([[:space:]]|$)' $rev -- '*.sh' | sed "s|^$rev:||" | grep -v -x 'scripts/ensure-metal-toolchain.sh'); do
  if ! git grep -q -F 'ensure-metal-toolchain.sh' $rev -- "$f"; then
    echo "notes-check: $f runs xcodebuild without scripts/ensure-metal-toolchain.sh first; the Metal tools are a disk image that must be mounted before the build"
    fail=1
  fi
done

for doc in CLAUDE.md README.md PROJECT.md docs/ARCHITECTURE.md "$start"; do
  for ref in $( { if [ -n "$rev" ]; then git show "$rev:$doc"; else cat "$doc"; fi; } 2>/dev/null | grep -o -E '`[A-Za-z0-9_./-]+\.md`' | tr -d '`' | sort -u); do
    git check-ignore -q --no-index -- "$ref" 2>/dev/null && continue
    case "$ref" in */*) cand="$ref";; *) cand="$ref"; [ -n "$(git ls-files $rev -- "$ref" 2>/dev/null)" ] || cand="docs/$ref";; esac
    if [ -z "$rev" ]; then [ -e "$cand" ] || [ -e "$ref" ] || { echo "notes-check: $doc points to $ref, which does not exist; drop or fix the reference"; fail=1; }
    else git cat-file -e "$rev:$ref" 2>/dev/null || git cat-file -e "$rev:$cand" 2>/dev/null || { echo "notes-check: $doc points to $ref, which does not exist; drop or fix the reference"; fail=1; }; fi
  done
done

[ $fail -eq 0 ] && echo "ok: notes have one start point, the current bundle ids, and no dead note links"
exit $fail

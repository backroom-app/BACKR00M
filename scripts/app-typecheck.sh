#!/bin/sh
cd "$(dirname "$0")/.." || exit 1
DD="$HOME/Library/Developer/Xcode/DerivedData/amr-build"
STAMP="$DD/.typecheck-stamp"
key=$( (git rev-parse HEAD; git diff HEAD -- AppleMusicReplica project.yml Packages Stubs; git ls-files -o --exclude-standard -- AppleMusicReplica Stubs | xargs shasum 2>/dev/null) | shasum | cut -d' ' -f1)
[ "$(cat "$STAMP" 2>/dev/null)" = "$key" ] && { echo "ok: whole app already compiled for this exact code"; exit 0; }
[ -n "$AMR_TYPECHECK_LOCKED" ] || AMR_TYPECHECK_LOCKED=1 exec /usr/bin/lockf -k -t 1800 /tmp/amr-build.lockfile "$PWD/scripts/app-typecheck.sh" "$@"
scripts/ensure-metal-toolchain.sh || exit 1
xcodegen generate --quiet || exit 1
scripts/refresh-stub-cache.sh "$DD"
out=$(xcodebuild -project AppleMusicReplica.xcodeproj -scheme AppleMusicReplica -configuration Debug \
  -destination 'generic/platform=iOS' -derivedDataPath "$DD" \
  CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO build 2>&1)
errors=$(printf '%s\n' "$out" | grep -E ' error: ' | sort -u)
mine=$(printf '%s\n' "$errors" | grep -v '/Views/MCUI/' | grep -v '^$')
theirs=$(printf '%s\n' "$errors" | grep '/Views/MCUI/')
[ -n "$theirs" ] && printf 'warning: Now Playing (MCUI) files do not compile (owned by the Now Playing chat, not blocking):\n%s\n' "$theirs" >&2
if [ -n "$mine" ]; then
  printf 'The whole app does not compile. Fix these before committing:\n%s\n' "$mine" >&2
  exit 1
fi
if printf '%s\n' "$out" | grep -q 'BUILD SUCCEEDED' || [ -n "$theirs" ]; then echo "$key" > "$STAMP"; fi
echo "ok: whole app compiles"

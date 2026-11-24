#!/bin/sh
cd "$(dirname "$0")/.." || exit 1
hits=$(grep -nE '\brmdir\b|mkdir [^ ]*\.lock' gate.sh scripts/*.sh | grep -v '^scripts/no-folder-locks.sh:')
[ -z "$hits" ] || { echo "Scripts lock with /usr/bin/lockf; a lock folder needs deleting, which the delete guard stops for confirmation:"; echo "$hits"; exit 1; }

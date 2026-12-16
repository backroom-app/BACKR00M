#!/bin/zsh
cd "${0:A:h}/../.."
command -v node >/dev/null 2>&1 || { scripts/skip-step.sh "song-preview: skipped (no node)"; exit; }
[[ -f website/functions/lib/song-preview.js ]] || { print -r -- "song-preview: website/functions/lib/song-preview.js is missing"; exit 1; }
tmpdir=$(mktemp -d)
cp website/functions/lib/song-preview.js $tmpdir/song-preview.mjs
cp scripts/tests/song-preview/main.mjs $tmpdir/main.mjs
node $tmpdir/main.mjs; code=$?
rm -rf $tmpdir
exit $code

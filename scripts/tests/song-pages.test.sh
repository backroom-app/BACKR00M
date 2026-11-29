#!/bin/sh
cd "$(dirname "$0")/../.." || exit 1
scripts/song-pages-one-path.sh scripts/tests/song-pages/bad >/dev/null && { echo "FAIL: song-pages check missed a hand-made paging list"; exit 1; }
scripts/song-pages-one-path.sh || exit 1
echo "song pages: ok"

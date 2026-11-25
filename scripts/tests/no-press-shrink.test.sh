#!/bin/zsh
cd "${0:A:h}/../.."
scripts/no-press-shrink.sh scripts/tests/no-press-shrink/bad >/dev/null && { echo "no-press-shrink: bad case passed"; exit 1; }
scripts/no-press-shrink.sh scripts/tests/no-press-shrink/good >/dev/null || { echo "no-press-shrink: good case failed"; exit 1; }
echo "no-press-shrink: ok"

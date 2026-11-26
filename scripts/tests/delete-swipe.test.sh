#!/bin/zsh
cd "${0:A:h}/../.."
scripts/delete-swipe-one-way.sh scripts/tests/delete-swipe/bad >/dev/null && { echo "delete-swipe: bad case passed"; exit 1; }
scripts/delete-swipe-one-way.sh scripts/tests/delete-swipe/good >/dev/null || { echo "delete-swipe: good case failed"; exit 1; }
scripts/delete-swipe-one-way.sh || exit 1
echo "delete-swipe: ok"

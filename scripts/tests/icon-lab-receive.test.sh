#!/bin/zsh
cd "${0:A:h}/../.." || exit 1
tmpdir=$(mktemp -d)
trap 'rm -rf "$tmpdir"' EXIT
PYTHONDONTWRITEBYTECODE=1 python3 scripts/tests/icon-lab-receive/test_receive.py "$tmpdir"

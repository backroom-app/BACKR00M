#!/bin/sh
echo "$1"
[ -z "$CI" ] || { echo "No step may skip in CI: scripts/ci-tools.sh installs what it needs."; exit 1; }

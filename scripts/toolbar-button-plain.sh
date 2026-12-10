#!/bin/zsh
cd "${0:A:h}/.."
exec python3 scripts/toolbar-button-plain.py "$@"

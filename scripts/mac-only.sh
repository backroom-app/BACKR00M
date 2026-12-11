#!/bin/zsh
if [[ $(uname) == Darwin ]]; then
  "$@"
  exit $?
fi
print -r -- "skipped off macOS (runs in the IPA job's gate): $*"
exit 0

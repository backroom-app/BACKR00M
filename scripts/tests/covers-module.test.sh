#!/bin/zsh
cd "${0:A:h}/../.."
command -v node >/dev/null 2>&1 || { scripts/skip-step.sh "covers-module: skipped, no node"; exit }
node modules/covers/test-offline.mjs

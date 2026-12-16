#!/bin/zsh
if [[ -n $1 ]]; then exec python3 -I ${0:A:h}/check.py $1; fi
exec python3 -I ${0:A:h}/check.py ${0:A:h}/../../../Backroom --real

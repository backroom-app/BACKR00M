#!/bin/zsh
exec python3 -I ${0:A:h}/check.py ${1:-${0:A:h}/../../../Backroom}

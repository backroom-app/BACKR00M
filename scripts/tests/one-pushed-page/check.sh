#!/bin/zsh
root=${1:-${0:A:h}/../../../Backroom}
exec python3 -I ${0:A:h}/check.py $root

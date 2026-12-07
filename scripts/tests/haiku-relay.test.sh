#!/bin/zsh
cd "${0:A:h}/../haiku-relay" || exit 1
PYTHONDONTWRITEBYTECODE=1 python3 test_relay.py

#!/bin/sh
cd "$(dirname "$0")/.." || exit 1
pkill -f 'haiku-relay/relay.py'
RELAY_MATCH= HAIKU_RELAY_PORT=8766 nohup python3 scripts/haiku-relay/relay.py >> reverse/wave/relay-kimi.log 2>&1 &
echo "relay on 127.0.0.1:8766, all requests go to Anthropic"

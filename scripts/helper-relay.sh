#!/bin/sh
cd "$(dirname "$0")/.." || exit 1
curl -s -m 2 -o /dev/null http://127.0.0.1:8766/ 2>/dev/null && { echo "relay already running"; exit 0; }
RELAY_HOST=kiosapi.com RELAY_PATH=/v1/chat/completions RELAY_MODEL=deepseek-v4-flash-free RELAY_KEY_NAME=KIOS_API_KEY RELAY_REASONING_STYLE=field RELAY_RPM=14 HAIKU_RELAY_EFFORT=high HAIKU_RELAY_PORT=8766 \
  nohup python3 scripts/haiku-relay/relay.py >> reverse/wave/relay-kimi.log 2>&1 &
echo "relay started on 127.0.0.1:8766"

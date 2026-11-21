#!/bin/sh
cd "$(dirname "$0")/.." || exit 1
curl -s -m 2 -o /dev/null http://127.0.0.1:8766/ 2>/dev/null && { echo "relay already running"; exit 0; }
RELAY_HOST=api.numes.ai RELAY_PATH=/api/v1/chat/completions RELAY_MODEL=deepseek/deepseek-v4.1-flash:free RELAY_KEY_NAME=NUMES_API_KEY RELAY_REASONING_STYLE=object HAIKU_RELAY_EFFORT=high HAIKU_RELAY_PORT=8766 \
  nohup python3 scripts/haiku-relay/relay.py >> reverse/wave/relay-kimi.log 2>&1 &
echo "relay started on 127.0.0.1:8766"

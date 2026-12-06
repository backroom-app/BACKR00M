#!/bin/sh
cd "$(dirname "$0")/.." || exit 1
pgrep -f 'haiku-relay/relay\.py' >/dev/null && { curl -s -m 2 -o /dev/null http://127.0.0.1:8766/ 2>/dev/null; [ $? -ne 7 ]; } && { echo "relay already running"; exit 0; }
mkdir -p reverse/wave
RELAY_HOST=kiosapi.com RELAY_PATH=/v1/chat/completions RELAY_MODEL=deepseek-v4-flash-free RELAY_KEY_NAME=KIOS_API_KEY RELAY_REASONING_STYLE=field RELAY_RPM=14 HAIKU_RELAY_EFFORT=high HAIKU_RELAY_PORT=8766 \
  nohup python3 scripts/haiku-relay/relay.py >> reverse/wave/relay-kimi.log 2>&1 &
pid=$!
sleep 1
kill -0 "$pid" 2>/dev/null || { echo "relay did not start (is port 8766 taken?):" >&2; tail -n 5 reverse/wave/relay-kimi.log >&2; exit 1; }
echo "relay started on 127.0.0.1:8766"

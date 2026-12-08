#!/bin/sh
cd "$(dirname "$0")/.." || exit 1
pkill -f 'haiku-relay/relay.py'
for i in 1 2 3 4 5 6 7 8 9 10; do pgrep -f 'haiku-relay/relay.py' >/dev/null || break; sleep 0.2; done
mkdir -p reverse/wave
RELAY_MATCH= HAIKU_RELAY_PORT=8766 nohup python3 scripts/haiku-relay/relay.py >> reverse/wave/relay-kimi.log 2>&1 &
pid=$!
sleep 1
kill -0 "$pid" 2>/dev/null || { echo "relay did not start (is port 8766 taken?):" >&2; tail -n 5 reverse/wave/relay-kimi.log >&2; exit 1; }
echo "relay on 127.0.0.1:8766, all requests go to Anthropic"

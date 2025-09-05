#!/usr/bin/env bash
set -euo pipefail
URL="$1"
# Try /health up to 10 times
for i in {1..10}; do
    code=$(curl -s -o /dev/null -w "%{http_code}" "$URL/health") || true
    if [ "$code" == "200" ]; then
        echo "SMOKE OK"
        exit 0
    fi
    echo "waiting ($i) ..."
    sleep 5
done
echo "SMOKE FAILED" >&2
exit 1
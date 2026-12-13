#!/usr/bin/env bash
# Phase 2 Level 2/3: two tiny backends on :8001 and :8002, each with its own page,
# so you can see nginx alternate between them.
#
#   bash start_backends.sh          # start both
#   bash start_backends.sh stop     # stop both (for the 502 drill)

set -euo pipefail

base="/tmp/practice-backends"

if [[ "${1:-start}" == "stop" ]]; then
  pkill -f "http.server 800[12]" && echo "backends stopped" || echo "nothing running"
  exit 0
fi

for n in 1 2; do
  dir="$base/$n"
  mkdir -p "$dir"
  label=$([[ $n == 1 ]] && echo A || echo B)
  echo "<h1>backend $label on port 800$n</h1>" > "$dir/index.html"
  (cd "$dir" && nohup python3 -m http.server "800$n" --bind 127.0.0.1 > "$base/$n.log" 2>&1 &)
done
sleep 1
curl -s localhost:8001/ && curl -s localhost:8002/
echo "logs: $base/1.log $base/2.log"

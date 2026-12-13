#!/usr/bin/env bash
# Phase 7 Level 3 "Timed incident". Give this script to a friend, or run it
# yourself without peeking: it picks ONE failure at random and breaks the
# running stack (started with `make monitoring`) in that way.
#
#   bash break-it.sh            # breaks something; start your timer
#   bash break-it.sh reveal     # after your postmortem: what was it?
#   bash break-it.sh heal       # put everything back
#
# Run from the hello-ops repo root.

set -euo pipefail

state=/tmp/.break-it-scenario
pids=/tmp/.break-it-pids
compose=(docker compose -f docker-compose.yml -f monitoring/docker-compose.monitoring.yml)
predict_body='{"sepal_length":5.1,"sepal_width":3.5,"petal_length":1.4,"petal_width":0.2}'

traffic() {   # normal background traffic, so dashboards have something to show
  while true; do
    curl -s -o /dev/null localhost:8000/ || true
    curl -s -o /dev/null -X POST localhost:8000/predict -H 'content-type: application/json' -d "$predict_body" || true
    sleep 0.2
  done
}
error_storm() { while true; do curl -s -o /dev/null localhost:8000/chaos/error || true; sleep 0.05; done; }
slow_storm()  { while true; do curl -s -o /dev/null localhost:8000/slow & sleep 0.1; done; }

start_bg() { "$@" >/dev/null 2>&1 & echo $! >> "$pids"; }

case "${1:-break}" in
  reveal)
    if [[ -f "$state" ]]; then echo "The failure was: $(cat "$state")"; else echo "nothing broken yet"; fi
    exit 0 ;;
  heal)
    if [[ -f "$pids" ]]; then xargs -r kill < "$pids" 2>/dev/null || true; rm -f "$pids"; fi
    "${compose[@]}" up -d --force-recreate hello-ops redis >/dev/null
    rm -f "$state"
    echo "healed"
    exit 0 ;;
  break) ;;
  *) echo "usage: $0 [break|reveal|heal]" >&2; exit 1 ;;
esac

scenarios=(redis-down error-storm slow-endpoint missing-model)
pick="${scenarios[RANDOM % ${#scenarios[@]}]}"
echo "$pick" > "$state"
: > "$pids"
start_bg traffic

case "$pick" in
  redis-down)    "${compose[@]}" stop redis >/dev/null ;;
  error-storm)   start_bg error_storm ;;
  slow-endpoint) start_bg slow_storm ;;
  missing-model)
    # The file is renamed inside the container, so the restart comes up with no model.
    docker exec hello-ops mv /app/model/model.joblib /app/model/model.joblib.bak
    docker restart hello-ops >/dev/null ;;
esac

echo "Something is now broken. Start your timer. Use the dashboard, alerts and logs to find it."

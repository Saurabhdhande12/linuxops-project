#!/usr/bin/env bash
set -Eeuo pipefail
mkdir -p /app/data
(
  while true; do
    /app/monitor.sh || echo "Monitor collection failed" >&2
    sleep "${MONITOR_INTERVAL:-15}"
  done
) &
exec gunicorn --bind 0.0.0.0:8080 --workers 2 --access-logfile - app:app

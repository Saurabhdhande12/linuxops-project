#!/usr/bin/env bash
set -Eeuo pipefail
cd "$(dirname "$0")/.."
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
mkdir -p data

# Run the Bash collector in the background while Flask serves the dashboard.
(
  while true; do
    APP_DIR="$PWD" ./monitor.sh || echo "Metrics collection failed" >&2
    sleep 15
  done
) &
MONITOR_PID=$!
cleanup() {
  kill "$MONITOR_PID" 2>/dev/null || true
}
trap cleanup EXIT INT TERM

python app.py

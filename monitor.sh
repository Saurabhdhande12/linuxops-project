#!/usr/bin/env bash
set -Eeuo pipefail

APP_DIR="${APP_DIR:-/app}"
DATA_DIR="${APP_DIR}/data"
mkdir -p "$DATA_DIR"

# CPU usage from /proc/stat (difference between two samples).
read -r _ u1 n1 s1 i1 w1 irq1 sirq1 st1 _ < /proc/stat
idle1=$((i1 + w1))
total1=$((u1 + n1 + s1 + i1 + w1 + irq1 + sirq1 + st1))
sleep 1
read -r _ u2 n2 s2 i2 w2 irq2 sirq2 st2 _ < /proc/stat
idle2=$((i2 + w2))
total2=$((u2 + n2 + s2 + i2 + w2 + irq2 + sirq2 + st2))
total_delta=$((total2 - total1))
idle_delta=$((idle2 - idle1))
if (( total_delta > 0 )); then
  cpu=$(awk -v t="$total_delta" -v i="$idle_delta" 'BEGIN { printf "%.1f", (1-i/t)*100 }')
else
  cpu="0.0"
fi

mem_total=$(awk '/MemTotal/ {print $2}' /proc/meminfo)
mem_available=$(awk '/MemAvailable/ {print $2}' /proc/meminfo)
memory=$(awk -v t="$mem_total" -v a="$mem_available" 'BEGIN { if(t>0) printf "%.1f", (t-a)/t*100; else print "0.0" }')
disk=$(df -P / | awk 'NR==2 {gsub("%","",$5); print $5}')
uptime_text=$(awk '{days=int($1/86400); hours=int(($1%86400)/3600); mins=int(($1%3600)/60); if(days>0) printf "%dd %dh %dm",days,hours,mins; else printf "%dh %dm",hours,mins}' /proc/uptime)
host=$(hostname)

# Keep service checks portable: systemd services are checked when systemctl exists.
services_json='[]'
if command -v systemctl >/dev/null 2>&1; then
  services_json=$(python3 - <<'PY'
import json, subprocess
names = ["ssh", "cron", "docker"]
items = []
for name in names:
    p = subprocess.run(["systemctl", "is-active", name], capture_output=True, text=True)
    state = p.stdout.strip() or "unknown"
    items.append({"name": name, "status": state})
print(json.dumps(items))
PY
)
fi

export CPU="$cpu" MEMORY="$memory" DISK="$disk" UPTIME="$uptime_text" HOST="$host" SERVICES="$services_json"
python3 - "$DATA_DIR/metrics.json" <<'PY'
import json, os, sys
from datetime import datetime, timezone
payload = {
    "hostname": os.environ["HOST"],
    "cpu_percent": float(os.environ["CPU"]),
    "memory_percent": float(os.environ["MEMORY"]),
    "disk_percent": float(os.environ["DISK"]),
    "uptime": os.environ["UPTIME"],
    "services": json.loads(os.environ["SERVICES"]),
    "timestamp": datetime.now(timezone.utc).isoformat(),
    "status": "healthy"
}
with open(sys.argv[1], "w") as f:
    json.dump(payload, f, indent=2)
PY
echo "[$(date -Is)] collected metrics: CPU=${cpu}% RAM=${memory}% DISK=${disk}%"

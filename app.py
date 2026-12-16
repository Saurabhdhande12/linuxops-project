from flask import Flask, jsonify, send_from_directory
from pathlib import Path
import json

app = Flask(__name__, static_folder="static")
METRICS_FILE = Path("data/metrics.json")

@app.get("/")
def index():
    return send_from_directory("static", "index.html")

@app.get("/api/health")
def health():
    return jsonify({"status": "healthy", "service": "linuxops-dashboard"})

@app.get("/api/metrics")
def metrics():
    try:
        return jsonify(json.loads(METRICS_FILE.read_text()))
    except (FileNotFoundError, json.JSONDecodeError):
        return jsonify({
            "hostname": "unknown", "cpu_percent": 0, "memory_percent": 0,
            "disk_percent": 0, "uptime": "Waiting for first collection",
            "services": [], "timestamp": None, "status": "starting"
        })

if __name__ == "__main__":
    app.run(host="0.0.0.0", port=8080)

FROM python:3.12-slim
WORKDIR /app
RUN apt-get update && apt-get install -y --no-install-recommends procps coreutils util-linux && rm -rf /var/lib/apt/lists/*
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY app.py monitor.sh entrypoint.sh ./
COPY static ./static
RUN chmod +x /app/monitor.sh /app/entrypoint.sh && mkdir -p /app/data
EXPOSE 8080
ENV MONITOR_INTERVAL=15
ENTRYPOINT ["/app/entrypoint.sh"]

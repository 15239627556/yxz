#!/usr/bin/env bash
# Idempotently start the local infrastructure the GoogleImageSpider needs:
#   - MongoDB   (item storage, settings.MONGO_URI)
#   - Redis     (scrapy-redis dupefilter, settings.REDIS_URL)
#
# Safe to run on every boot: already-running services are left untouched.
set -euo pipefail

DATA_DIR="${GIS_DATA_DIR:-$HOME/.local/share/googleimagespider}"
MONGO_DATA_DIR="$DATA_DIR/mongodb"
LOG_DIR="$DATA_DIR/logs"
mkdir -p "$MONGO_DATA_DIR" "$LOG_DIR"

# --- Redis ---------------------------------------------------------------
if redis-cli ping >/dev/null 2>&1; then
  echo "[start-services] Redis already running"
else
  echo "[start-services] Starting Redis on 127.0.0.1:6379"
  redis-server --daemonize yes --bind 127.0.0.1 --port 6379 \
    --logfile "$LOG_DIR/redis.log"
fi

# --- MongoDB -------------------------------------------------------------
if mongosh --quiet --eval 'db.runCommand({ ping: 1 }).ok' >/dev/null 2>&1; then
  echo "[start-services] MongoDB already running"
else
  echo "[start-services] Starting MongoDB on 127.0.0.1:27017 (dbpath: $MONGO_DATA_DIR)"
  mongod --dbpath "$MONGO_DATA_DIR" --bind_ip 127.0.0.1 --port 27017 \
    --logpath "$LOG_DIR/mongod.log" --fork >/dev/null
fi

# --- Readiness -----------------------------------------------------------
for _ in $(seq 1 30); do
  if redis-cli ping >/dev/null 2>&1 \
    && mongosh --quiet --eval 'db.runCommand({ ping: 1 }).ok' >/dev/null 2>&1; then
    echo "[start-services] Redis and MongoDB are ready"
    exit 0
  fi
  sleep 1
done

echo "[start-services] ERROR: services did not become ready in time" >&2
exit 1

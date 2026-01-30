#!/usr/bin/env bash

set -e

####################################
# Config
####################################

REDIS_CONTAINER="redis-dev"
ENV_FILE="../redis/.env"
RESULT_DIR="../benchmarks"
TIMESTAMP=$(date +"%Y%m%d_%H%M%S")
OUT_FILE="$RESULT_DIR/redis_benchmark_$TIMESTAMP.txt"

####################################
# Load env
####################################

if [ ! -f "$ENV_FILE" ]; then
  echo "❌ .env file not found: $ENV_FILE"
  exit 1
fi

export $(grep -v '^#' "$ENV_FILE" | xargs)

if [ -z "$REDIS_PASSWORD" ]; then
  echo "❌ REDIS_PASSWORD not set"
  exit 1
fi

####################################
# Checks
####################################

if ! docker ps | grep -q "$REDIS_CONTAINER"; then
  echo "❌ Redis container not running: $REDIS_CONTAINER"
  exit 1
fi

mkdir -p "$RESULT_DIR"

####################################
# Start
####################################

echo "🚀 Redis Benchmark Started"
echo "Container : $REDIS_CONTAINER"
echo "Time      : $TIMESTAMP"
echo "--------------------------------" | tee "$OUT_FILE"

####################################
# Function
####################################

run_test () {
  NAME=$1
  CMD=$2

  echo "" | tee -a "$OUT_FILE"
  echo "▶️  $NAME" | tee -a "$OUT_FILE"
  echo "--------------------------------" | tee -a "$OUT_FILE"

  docker exec "$REDIS_CONTAINER" sh -c "$CMD" \
    | tee -a "$OUT_FILE"
}

####################################
# Tests
####################################

# Basic
run_test "PING / SET / GET (100k)" "
redis-benchmark -a $REDIS_PASSWORD \
-t ping,set,get \
-n 100000
"

# Throughput
run_test "High Throughput (1M req, 50c, P16)" "
redis-benchmark -a $REDIS_PASSWORD \
-n 1000000 \
-c 50 \
-P 16
"

# Queue (Lists)
run_test "Queue Test (LPUSH/LPOP)" "
redis-benchmark -a $REDIS_PASSWORD \
-t lpush,lpop \
-n 500000 \
-c 20
"

# Streams
run_test "Streams (XADD/XREAD)" "
redis-benchmark -a $REDIS_PASSWORD \
-t xadd,xread \
-n 200000
"

###########


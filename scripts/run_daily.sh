#!/usr/bin/env bash
set -euo pipefail
DT="${1:?usage: run_daily.sh yyyy-MM-dd}"

spark-submit \
  --master yarn \
  --deploy-mode cluster \
  --name "ev-offline-warehouse-${DT}" \
  --executor-memory 4G \
  --executor-cores 2 \
  --num-executors 10 \
  --conf spark.sql.shuffle.partitions=200 \
  --conf spark.sql.adaptive.enabled=true \
  spark/vehicle_daily_etl.py --dt "$DT"

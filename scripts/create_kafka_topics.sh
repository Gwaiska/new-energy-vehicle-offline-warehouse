#!/usr/bin/env bash
set -euo pipefail
BROKERS="${KAFKA_BROKERS:-kafka-01:9092,kafka-02:9092,kafka-03:9092}"
for topic in ev_vehicle_log ev_charging_record ev_fault_alarm; do
  kafka-topics.sh --bootstrap-server "$BROKERS" --create --if-not-exists \
    --topic "$topic" --partitions 12 --replication-factor 3
done

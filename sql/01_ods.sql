-- ODS: raw JSON logs landed from Kafka/HDFS
CREATE DATABASE IF NOT EXISTS ev_dw;

CREATE TABLE IF NOT EXISTS ev_dw.ods_vehicle_log (
    vehicle_id STRING,
    event_time STRING,
    trip_id STRING,
    trip_mileage_km DOUBLE,
    energy_consumed_kwh DOUBLE,
    soc DOUBLE,
    speed_kmh DOUBLE,
    longitude DOUBLE,
    latitude DOUBLE
)
PARTITIONED BY (dt STRING)
STORED AS ORC;

CREATE TABLE IF NOT EXISTS ev_dw.ods_charging_record (
    charge_id STRING,
    vehicle_id STRING,
    station_id STRING,
    start_time STRING,
    end_time STRING,
    charge_kwh DOUBLE,
    start_soc DOUBLE,
    end_soc DOUBLE
)
PARTITIONED BY (dt STRING)
STORED AS ORC;

CREATE TABLE IF NOT EXISTS ev_dw.ods_fault_alarm (
    alarm_id STRING,
    vehicle_id STRING,
    alarm_time STRING,
    alarm_type STRING,
    alarm_level STRING,
    alarm_desc STRING
)
PARTITIONED BY (dt STRING)
STORED AS ORC;

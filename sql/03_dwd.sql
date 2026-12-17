-- DWD: cleaned, deduplicated detail facts. Run with dt=yyyy-MM-dd.
CREATE TABLE IF NOT EXISTS ev_dw.dwd_vehicle_trip_detail (
    trip_id STRING,
    vehicle_id STRING,
    event_time TIMESTAMP,
    trip_mileage_km DOUBLE,
    energy_consumed_kwh DOUBLE,
    soc DOUBLE,
    is_valid INT
)
PARTITIONED BY (dt STRING)
STORED AS ORC;

INSERT OVERWRITE TABLE ev_dw.dwd_vehicle_trip_detail PARTITION (dt='${dt}')
SELECT
    trip_id,
    vehicle_id,
    CAST(event_time AS TIMESTAMP) AS event_time,
    trip_mileage_km,
    energy_consumed_kwh,
    soc,
    CASE
        WHEN vehicle_id IS NULL OR trip_id IS NULL THEN 0
        WHEN trip_mileage_km < 0 OR energy_consumed_kwh < 0 THEN 0
        WHEN soc < 0 OR soc > 100 THEN 0
        ELSE 1
    END AS is_valid
FROM (
    SELECT *,
           ROW_NUMBER() OVER (PARTITION BY trip_id ORDER BY event_time DESC) AS rn
    FROM ev_dw.ods_vehicle_log
    WHERE dt='${dt}'
) t
WHERE rn = 1;

CREATE TABLE IF NOT EXISTS ev_dw.dwd_charging_detail (
    charge_id STRING,
    vehicle_id STRING,
    station_id STRING,
    start_time TIMESTAMP,
    end_time TIMESTAMP,
    charge_kwh DOUBLE,
    charge_minutes DOUBLE
)
PARTITIONED BY (dt STRING)
STORED AS ORC;

INSERT OVERWRITE TABLE ev_dw.dwd_charging_detail PARTITION (dt='${dt}')
SELECT
    charge_id,
    vehicle_id,
    station_id,
    CAST(start_time AS TIMESTAMP),
    CAST(end_time AS TIMESTAMP),
    charge_kwh,
    (UNIX_TIMESTAMP(end_time) - UNIX_TIMESTAMP(start_time)) / 60.0 AS charge_minutes
FROM ev_dw.ods_charging_record
WHERE dt='${dt}'
  AND charge_id IS NOT NULL
  AND charge_kwh >= 0;

CREATE TABLE IF NOT EXISTS ev_dw.dwd_fault_alarm_detail (
    alarm_id STRING,
    vehicle_id STRING,
    alarm_time TIMESTAMP,
    alarm_type STRING,
    alarm_level STRING
)
PARTITIONED BY (dt STRING)
STORED AS ORC;

INSERT OVERWRITE TABLE ev_dw.dwd_fault_alarm_detail PARTITION (dt='${dt}')
SELECT alarm_id, vehicle_id, CAST(alarm_time AS TIMESTAMP), alarm_type, alarm_level
FROM (
    SELECT *,
           ROW_NUMBER() OVER (PARTITION BY alarm_id ORDER BY alarm_time DESC) AS rn
    FROM ev_dw.ods_fault_alarm
    WHERE dt='${dt}'
) t
WHERE rn = 1;

-- DWS: daily subject summaries
CREATE TABLE IF NOT EXISTS ev_dw.dws_vehicle_day (
    vehicle_id STRING,
    trip_count BIGINT,
    total_mileage_km DOUBLE,
    total_energy_kwh DOUBLE,
    energy_per_100km DOUBLE,
    alarm_count BIGINT
)
PARTITIONED BY (dt STRING)
STORED AS ORC;

INSERT OVERWRITE TABLE ev_dw.dws_vehicle_day PARTITION (dt='${dt}')
SELECT
    t.vehicle_id,
    COUNT(*) AS trip_count,
    SUM(t.trip_mileage_km) AS total_mileage_km,
    SUM(t.energy_consumed_kwh) AS total_energy_kwh,
    CASE WHEN SUM(t.trip_mileage_km) > 0
         THEN SUM(t.energy_consumed_kwh) / SUM(t.trip_mileage_km) * 100
    END AS energy_per_100km,
    COALESCE(a.alarm_count, 0) AS alarm_count
FROM ev_dw.dwd_vehicle_trip_detail t
LEFT JOIN (
    SELECT vehicle_id, COUNT(*) AS alarm_count
    FROM ev_dw.dwd_fault_alarm_detail
    WHERE dt='${dt}'
    GROUP BY vehicle_id
) a ON t.vehicle_id = a.vehicle_id
WHERE t.dt='${dt}' AND t.is_valid=1
GROUP BY t.vehicle_id, a.alarm_count;

CREATE TABLE IF NOT EXISTS ev_dw.dws_charging_station_day (
    station_id STRING,
    charge_count BIGINT,
    total_charge_kwh DOUBLE,
    avg_charge_minutes DOUBLE
)
PARTITIONED BY (dt STRING)
STORED AS ORC;

INSERT OVERWRITE TABLE ev_dw.dws_charging_station_day PARTITION (dt='${dt}')
SELECT station_id, COUNT(*), SUM(charge_kwh), AVG(charge_minutes)
FROM ev_dw.dwd_charging_detail
WHERE dt='${dt}'
GROUP BY station_id;

CREATE TABLE IF NOT EXISTS ev_dw.dws_fault_day (
    alarm_type STRING,
    alarm_level STRING,
    alarm_count BIGINT,
    alarm_vehicle_count BIGINT
)
PARTITIONED BY (dt STRING)
STORED AS ORC;

INSERT OVERWRITE TABLE ev_dw.dws_fault_day PARTITION (dt='${dt}')
SELECT alarm_type, alarm_level, COUNT(*), COUNT(DISTINCT vehicle_id)
FROM ev_dw.dwd_fault_alarm_detail
WHERE dt='${dt}'
GROUP BY alarm_type, alarm_level;

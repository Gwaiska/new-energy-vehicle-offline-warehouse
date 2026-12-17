-- ADS: report-facing indicators for FineBI
CREATE TABLE IF NOT EXISTS ev_dw.ads_mileage_trend (
    total_mileage_km DOUBLE,
    active_vehicle_count BIGINT,
    avg_mileage_per_vehicle DOUBLE
)
PARTITIONED BY (dt STRING)
STORED AS ORC;

INSERT OVERWRITE TABLE ev_dw.ads_mileage_trend PARTITION (dt='${dt}')
SELECT
    SUM(total_mileage_km),
    COUNT(DISTINCT vehicle_id),
    AVG(total_mileage_km)
FROM ev_dw.dws_vehicle_day
WHERE dt='${dt}';

CREATE TABLE IF NOT EXISTS ev_dw.ads_energy_rank (
    vehicle_id STRING,
    brand STRING,
    model STRING,
    total_mileage_km DOUBLE,
    energy_per_100km DOUBLE,
    energy_rank BIGINT
)
PARTITIONED BY (dt STRING)
STORED AS ORC;

INSERT OVERWRITE TABLE ev_dw.ads_energy_rank PARTITION (dt='${dt}')
SELECT
    d.vehicle_id, v.brand, v.model, d.total_mileage_km, d.energy_per_100km,
    RANK() OVER (ORDER BY d.energy_per_100km ASC) AS energy_rank
FROM ev_dw.dws_vehicle_day d
LEFT JOIN ev_dw.dim_vehicle v ON d.vehicle_id = v.vehicle_id
WHERE d.dt='${dt}' AND d.total_mileage_km >= 20;

CREATE TABLE IF NOT EXISTS ev_dw.ads_alarm_distribution (
    alarm_type STRING,
    alarm_level STRING,
    alarm_count BIGINT,
    alarm_vehicle_count BIGINT
)
PARTITIONED BY (dt STRING)
STORED AS ORC;

INSERT OVERWRITE TABLE ev_dw.ads_alarm_distribution PARTITION (dt='${dt}')
SELECT alarm_type, alarm_level, alarm_count, alarm_vehicle_count
FROM ev_dw.dws_fault_day
WHERE dt='${dt}';

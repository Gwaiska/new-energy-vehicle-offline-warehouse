-- DIM: slowly changing descriptive attributes
CREATE TABLE IF NOT EXISTS ev_dw.dim_vehicle (
    vehicle_id STRING,
    brand STRING,
    model STRING,
    battery_capacity_kwh DOUBLE,
    manufacture_year INT
) STORED AS ORC;

CREATE TABLE IF NOT EXISTS ev_dw.dim_date (
    date_id STRING,
    year INT,
    month INT,
    day INT,
    week_of_year INT,
    is_weekend INT
) STORED AS ORC;

CREATE TABLE IF NOT EXISTS ev_dw.dim_charging_station (
    station_id STRING,
    station_name STRING,
    city STRING,
    district STRING,
    operator_name STRING
) STORED AS ORC;

# 数据字典

## ODS 层

| 表名 | 说明 | 粒度 | 分区 |
| --- | --- | --- | --- |
| `ods_vehicle_log` | 车辆行驶与状态日志 | 一条日志事件 | `dt` |
| `ods_charging_record` | 充电订单与充电过程记录 | 一次充电记录 | `dt` |
| `ods_fault_alarm` | 车辆故障告警 | 一条告警事件 | `dt` |

## DIM 层

| 表名 | 说明 | 主键 |
| --- | --- | --- |
| `dim_vehicle` | 车辆品牌、车型、电池容量等属性 | `vehicle_id` |
| `dim_date` | 日期、周、月、季度、是否工作日 | `date_id` |
| `dim_charging_station` | 充电站位置与运营属性 | `station_id` |

## DWD 层

| 表名 | 说明 | 粒度 |
| --- | --- | --- |
| `dwd_vehicle_trip_detail` | 清洗后的行驶明细 | 一段行程 |
| `dwd_charging_detail` | 清洗后的充电明细 | 一次充电 |
| `dwd_fault_alarm_detail` | 标准化后的告警明细 | 一条告警 |

## DWS 层

| 表名 | 说明 | 粒度 |
| --- | --- | --- |
| `dws_vehicle_day` | 单车日里程、电耗、行程与告警汇总 | 车辆 × 日期 |
| `dws_charging_station_day` | 充电站日充电量、次数与时长汇总 | 充电站 × 日期 |
| `dws_fault_day` | 告警类型日汇总 | 告警类型 × 日期 |

## ADS 层

| 表名 | 说明 | 用途 |
| --- | --- | --- |
| `ads_mileage_trend` | 每日总里程与活跃车辆趋势 | 里程趋势图 |
| `ads_energy_rank` | 车型或车辆能耗排行 | 能耗排行 |
| `ads_alarm_distribution` | 告警类型与等级分布 | 告警分布图 |

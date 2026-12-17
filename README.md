# 新能源汽车离线数据仓库

基于 Hadoop、Hive、Spark、Kafka、Flume 与 DolphinScheduler 的新能源汽车离线数仓项目。项目将车辆行驶日志、充电记录和故障告警等数据统一采集、清洗、建模与汇总，为运营分析提供里程趋势、能耗排行、充电效率和告警分布等指标。

> 本仓库中的样例数据为脱敏构造的合成数据，仅用于演示数据链路与表结构，不包含真实车辆或用户信息。

## 项目亮点

- **五层数仓架构**：ODS → DIM → DWD → DWS → ADS，原始数据、维度、明细、汇总与应用指标分层管理。
- **两级 Flume 采集**：边缘节点采集车辆 JSON 日志，汇聚节点统一写入 Kafka，降低单点故障与日志洪峰对存储层的冲击。
- **Kafka 缓冲削峰**：采集与落盘解耦，消费端按日分区写入 HDFS。
- **Spark on YARN 计算**：使用 Spark SQL 完成清洗、关联与聚合，并通过分区裁剪、广播小表、Shuffle 分区调优提升批处理效率。
- **自动化调度**：DolphinScheduler 编排采集校验、ETL、数据质量检查与 ADS 指标产出，支持失败重试与按日补数。
- **可视化分析**：ADS 层指标可对接 FineBI，展示里程趋势、能耗排行、告警分布与充电站运营情况。

## 数据链路

```mermaid
flowchart LR
    A[车辆日志 / 充电记录 / 故障告警] --> B[Flume 一级采集]
    B --> C[Flume 二级汇聚]
    C --> D[Kafka]
    D --> E[HDFS 原始文件]
    E --> F[ODS]
    F --> G[DWD 明细层]
    H[DIM 维度层] --> G
    G --> I[DWS 汇总层]
    I --> J[ADS 指标层]
    J --> K[FineBI 可视化]
    L[DolphinScheduler] -.调度与补数.-> F
    L -.调度与补数.-> G
    L -.调度与补数.-> I
    L -.调度与补数.-> J
```

## 数仓分层

| 层级 | 职责 | 代表表 |
| --- | --- | --- |
| ODS | 原始数据接入，保留源数据结构 | `ods_vehicle_log`、`ods_charging_record`、`ods_fault_alarm` |
| DIM | 车辆、日期、充电站等维度 | `dim_vehicle`、`dim_date`、`dim_charging_station` |
| DWD | 清洗、去重、标准化后的明细事实 | `dwd_vehicle_trip_detail`、`dwd_charging_detail`、`dwd_fault_alarm_detail` |
| DWS | 按车辆、充电站、日期等主题汇总 | `dws_vehicle_day`、`dws_charging_station_day`、`dws_fault_day` |
| ADS | 面向报表与运营分析的指标 | `ads_mileage_trend`、`ads_energy_rank`、`ads_alarm_distribution` |

## 目录结构

```text
.
├── config/flume/        # Flume 两级采集配置
├── data/sample/         # 合成样例数据
├── docs/                # 架构、数据字典与指标口径
├── scheduler/           # DolphinScheduler 调度说明
├── scripts/             # Kafka 建 Topic、每日任务脚本
├── spark/               # PySpark 批处理与本地演示程序
├── sql/                 # ODS / DIM / DWD / DWS / ADS 建表与 ETL
└── tests/               # 本地演示逻辑测试
```

## 快速体验（本地演示）

本地演示不依赖 Hadoop 集群，使用样例 JSONL 模拟 ODS 到 DWS 的日汇总过程：

```bash
python3 spark/demo_local.py   --input data/sample/vehicle_logs_sample.jsonl   --output output/vehicle_day_summary.csv
```

运行测试：

```bash
python3 -m unittest discover -s tests
```

## 集群运行

1. 按 `config/flume/` 配置两级 Flume Agent，并将日志写入 Kafka。
2. 执行 `scripts/create_kafka_topics.sh` 创建 Topic。
3. 依次执行 `sql/` 下的建表脚本。
4. 使用 `scripts/run_daily.sh 2026-05-01` 提交当日 Spark 批处理任务。
5. 在 DolphinScheduler 中按 `scheduler/README.md` 配置依赖、重试与补数策略。
6. 将 ADS 层表对接 FineBI 或其他 BI 工具。

## 核心指标

- 日行驶里程、单车日均里程
- 百公里电耗、充电量与充电时长
- 故障告警次数、告警车辆数与告警类型分布
- 充电站充电次数、充电量与平均充电效率

指标定义见 [docs/metrics.md](docs/metrics.md)，表结构见 [docs/data-dictionary.md](docs/data-dictionary.md)。

## 性能优化记录

Spark 参数调优应以同一批数据、同一集群资源下的实测耗时为准。建议将每次优化的基线、参数与耗时记录在下表中，避免只保留结论而无法复现。

| 日期 | 数据量 | 执行引擎 | 关键参数 | 耗时 | 备注 |
| --- | --- | --- | --- | --- | --- |
| 待填写 | 待填写 | Hive | 基线配置 | 待实测 | 优化前 |
| 待填写 | 待填写 | Spark on YARN | executor / shuffle partitions | 待实测 | 优化后 |

## 技术栈

Hadoop · HDFS · Hive · Spark SQL · PySpark · Kafka · Flume · DolphinScheduler · FineBI · Python · SQL

"""Daily Spark SQL ETL for the EV offline warehouse.

The SQL files under sql/ are the source of truth for table definitions.
This job runs the DWD/DWS/ADS statements for one dt partition on YARN.
"""
import argparse
from pathlib import Path

from pyspark.sql import SparkSession


def split_sql(text: str):
    return [s.strip() for s in text.split(";") if s.strip() and not s.strip().startswith("--")]


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--dt", required=True, help="partition date, yyyy-MM-dd")
    parser.add_argument("--sql-dir", default="sql")
    args = parser.parse_args()

    spark = SparkSession.builder.appName(f"ev-offline-warehouse-{args.dt}").enableHiveSupport().getOrCreate()
    try:
        for name in ("03_dwd.sql", "04_dws.sql", "05_ads.sql"):
            sql_text = (Path(args.sql_dir) / name).read_text(encoding="utf-8")
            for statement in split_sql(sql_text.replace("${dt}", args.dt)):
                spark.sql(statement)
    finally:
        spark.stop()


if __name__ == "__main__":
    main()

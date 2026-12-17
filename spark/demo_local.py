"""Local demo: aggregate synthetic vehicle logs into a vehicle-day summary.

This mirrors the ODS -> DWD(validity filter) -> DWS(vehicle-day) logic
without requiring a Hadoop cluster.
"""
import argparse
import csv
import json
from collections import defaultdict
from pathlib import Path


def summarize(rows):
    grouped = defaultdict(lambda: {"trip_count": 0, "total_mileage_km": 0.0, "total_energy_kwh": 0.0})
    for row in rows:
        if not row.get("vehicle_id") or not row.get("trip_id"):
            continue
        mileage = float(row.get("trip_mileage_km") or 0)
        energy = float(row.get("energy_consumed_kwh") or 0)
        soc = float(row.get("soc") or 0)
        if mileage < 0 or energy < 0 or not 0 <= soc <= 100:
            continue
        key = (row["event_time"][:10], row["vehicle_id"])
        grouped[key]["trip_count"] += 1
        grouped[key]["total_mileage_km"] += mileage
        grouped[key]["total_energy_kwh"] += energy

    result = []
    for (dt, vehicle_id), values in sorted(grouped.items()):
        mileage = values["total_mileage_km"]
        result.append({
            "dt": dt,
            "vehicle_id": vehicle_id,
            "trip_count": values["trip_count"],
            "total_mileage_km": round(mileage, 2),
            "total_energy_kwh": round(values["total_energy_kwh"], 2),
            "energy_per_100km": round(values["total_energy_kwh"] / mileage * 100, 2) if mileage else "",
        })
    return result


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--input", required=True)
    parser.add_argument("--output", required=True)
    args = parser.parse_args()

    rows = [json.loads(line) for line in Path(args.input).read_text(encoding="utf-8").splitlines() if line.strip()]
    result = summarize(rows)
    output = Path(args.output)
    output.parent.mkdir(parents=True, exist_ok=True)
    with output.open("w", newline="", encoding="utf-8") as f:
        writer = csv.DictWriter(f, fieldnames=list(result[0].keys()) if result else
                                ["dt", "vehicle_id", "trip_count", "total_mileage_km", "total_energy_kwh", "energy_per_100km"])
        writer.writeheader()
        writer.writerows(result)
    print(f"wrote {len(result)} rows to {output}")


if __name__ == "__main__":
    main()

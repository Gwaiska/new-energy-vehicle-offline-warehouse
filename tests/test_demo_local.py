import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "spark"))
from demo_local import summarize


class SummarizeTest(unittest.TestCase):
    def test_filters_invalid_rows_and_aggregates(self):
        rows = [
            {"vehicle_id": "EV001", "trip_id": "T1", "event_time": "2026-05-01 08:00:00",
             "trip_mileage_km": 50, "energy_consumed_kwh": 8, "soc": 70},
            {"vehicle_id": "EV001", "trip_id": "T2", "event_time": "2026-05-01 18:00:00",
             "trip_mileage_km": -1, "energy_consumed_kwh": 1, "soc": 60},
        ]
        result = summarize(rows)
        self.assertEqual(len(result), 1)
        self.assertEqual(result[0]["trip_count"], 1)
        self.assertEqual(result[0]["energy_per_100km"], 16.0)


if __name__ == "__main__":
    unittest.main()

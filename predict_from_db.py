from pathlib import Path
from datetime import date, timedelta
import calendar
import getpass
import json
import pandas as pd
import lightgbm as lgb
import psycopg

folder = Path("models/monthly_v1")
metadata = json.loads(
    (folder / "metadata.json").read_text(encoding="utf-8")
)
model = lgb.Booster(
    model_file=str(folder / "lightgbm_monthly.txt")
)

# Fixed historical date for testing the integration.
as_of = date(2026, 10, 14)
month_start = as_of.replace(day=1)
history_start = as_of - timedelta(days=29)
meter_number = "SEED-JO-2026-12"

password = getpass.getpass("PostgreSQL password: ")

with psycopg.connect(
    host="localhost", port=5432,
    dbname="voltsight", user="postgres",
    password=password, connect_timeout=10
) as conn:
    conn.read_only = True
    with conn.cursor() as cur:
        cur.execute("""
            SELECT meter_id, category_code
            FROM public.meter
            WHERE meter_number=%s AND is_simulated=TRUE
        """, (meter_number,))
        meters = cur.fetchall()
        if len(meters) != 1:
            raise ValueError("Expected exactly one simulated test meter")
        meter_id, category = meters[0]

        if category != "NON_SUBSIDIZED":
            raise ValueError("This example requires a non-subsidized meter")

        cur.execute("""
            SELECT day, kwh
            FROM public.daily_consumption
            WHERE meter_id=%s AND day BETWEEN %s AND %s
            ORDER BY day
        """, (meter_id, history_start, as_of))
        rows = cur.fetchall()

df = pd.DataFrame(rows, columns=["date", "kwh"])
df["date"] = pd.to_datetime(df["date"])
df["kwh"] = pd.to_numeric(df["kwh"])

expected_dates = pd.date_range(history_start, as_of)
if not pd.DatetimeIndex(df["date"]).equals(expected_dates):
    raise ValueError("Need 30 consecutive daily records")
if df["kwh"].isna().any() or (df["kwh"] < 0).any():
    raise ValueError("Invalid daily consumption")

days_in_month = calendar.monthrange(as_of.year, as_of.month)[1]
days_left = days_in_month - as_of.day
used = float(df.loc[
    df["date"] >= pd.Timestamp(month_start), "kwh"
].sum())

inputs = pd.DataFrame([{
    "day": as_of.day,
    "days_left": days_left,
    "month": as_of.month,
    "days_in_month": days_in_month,
    "month_to_date": used,
    "average_so_far": used / as_of.day,
    "recent_mean_7": float(df["kwh"].tail(7).mean()),
    "recent_mean_30": float(df["kwh"].mean())
}])

remaining_mean = max(
    float(model.predict(inputs[metadata["features"]])[0]), 0
)
prediction = used + remaining_mean * days_left
baseline = used / as_of.day * days_in_month

preview = {
    "meter_id": int(meter_id),
    "meter_number": meter_number,
    "category": category,
    "as_of": str(as_of),
    "month_to_date_kwh": used,
    "predicted_month_kwh": prediction,
    "baseline_month_kwh": baseline,
    "data_scope": "Synthetic seed data; integration test only"
}

out = folder / "db_forecast_preview.json"
out.write_text(json.dumps(preview, indent=2), encoding="utf-8")

print("Meter:", meter_number)
print("Forecast date:", as_of)
print("Consumption so far:", round(used, 3), "kWh")
print("LightGBM month forecast:", round(prediction, 3), "kWh")
print("Baseline month forecast:", round(baseline, 3), "kWh")
print("Preview saved:", out)
print("No database rows changed.")

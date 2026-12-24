import numpy as np
import pandas as pd
import lightgbm as lgb
import json

folder = "models/monthly_v1"

with open(f"{folder}/metadata.json", encoding="utf-8") as f:
    metadata = json.load(f)

model = lgb.Booster(model_file=f"{folder}/lightgbm_monthly.txt")

# Example: one household at the end of day 14.
data = pd.read_csv("data/monthly/test.csv")
row = data[data["day"] == 14].iloc[[0]].copy()

remaining_daily = max(
    float(model.predict(row[metadata["features"]])[0]), 0
)

used = float(row["month_to_date"].iloc[0])
days_left = int(row["days_left"].iloc[0])
predicted_total = used + remaining_daily * days_left

def energy_bill(kwh):
    return round(
        min(kwh, 1000) * 0.120
        + max(kwh - 1000, 0) * 0.150,
        3
    )

actual = float(row["actual_month_total"].iloc[0])

print("House:", row["house_id"].iloc[0])
print("Forecast date:", row["date"].iloc[0])
print("Consumption so far:", round(used, 2), "kWh")
print("Days remaining:", days_left)
print("Predicted month total:", round(predicted_total, 2), "kWh")
print("Estimated energy bill:", energy_bill(predicted_total), "JD")
print("--- Historical comparison only ---")
print("Actual month total:", round(actual, 2), "kWh")
print("Absolute consumption error:", round(abs(actual-predicted_total), 2), "kWh")
print("Bill uses non-subsidized energy tariff; extra charges excluded.")

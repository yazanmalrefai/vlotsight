from pathlib import Path
import pandas as pd

df = pd.read_csv(
    "data/processed/eshed38_clean.csv",
    parse_dates=["date"]
).sort_values(["house_id", "date"])

df["month_key"] = df["date"].dt.to_period("M")
df["day"] = df["date"].dt.day
df["days_in_month"] = df["date"].dt.days_in_month
df["days_left"] = df["days_in_month"] - df["day"]
df["month"] = df["date"].dt.month

daily = df.groupby("house_id")["kwh"]
df["recent_mean_7"] = daily.transform(
    lambda s: s.rolling(7).mean()
)
df["recent_mean_30"] = daily.transform(
    lambda s: s.rolling(30).mean()
)

monthly = df.groupby(["house_id", "month_key"])
df["month_to_date"] = monthly["kwh"].cumsum()
df["average_so_far"] = df["month_to_date"] / df["day"]

# Future month total is used ONLY to construct the training answer.
df["actual_month_total"] = monthly["kwh"].transform("sum")
df["month_records"] = monthly["date"].transform("nunique")

# Exclude incomplete months at the start/end of the dataset.
df = df[df["month_records"] == df["days_in_month"]].copy()

df["target_remaining_daily_mean"] = (
    (df["actual_month_total"] - df["month_to_date"])
    / df["days_left"].replace(0, float("nan"))
)

df["baseline_month_total"] = (
    df["average_so_far"] * df["days_in_month"]
)

# Forecast snapshots at the end of days 7, 14, 21 and 28.
df = df[
    df["day"].isin([7, 14, 21, 28])
    & (df["days_left"] > 0)
].copy()

features = [
    "day", "days_left", "month", "days_in_month",
    "month_to_date", "average_so_far",
    "recent_mean_7", "recent_mean_30"
]

df = df.dropna(subset=features + ["target_remaining_daily_mean"])
columns = [
    "date", "house_id", "actual_month_total",
    "target_remaining_daily_mean", "baseline_month_total"
] + features

out = Path("data/monthly")
out.mkdir(parents=True, exist_ok=True)

splits = {
    "train": df["date"] < "2024-01-01",
    "valid": (df["date"] >= "2024-01-01") & (df["date"] < "2025-01-01"),
    "test": df["date"] >= "2025-01-01"
}

for name, mask in splits.items():
    part = df.loc[mask, columns]
    assert not part.empty, f"Empty split: {name}"
    part.to_csv(out / f"{name}.csv", index=False)
    print(name, "Rows:", len(part),
          "From:", part["date"].min().date(),
          "To:", part["date"].max().date())

print("Monthly forecast data ready")

from pathlib import Path
import json
import numpy as np
import pandas as pd
import lightgbm as lgb
from sklearn.metrics import mean_absolute_error

features = [
    "day", "days_left", "month", "days_in_month",
    "month_to_date", "average_so_far",
    "recent_mean_7", "recent_mean_30"
]
target = "target_remaining_daily_mean"

train = pd.read_csv("data/monthly/train.csv")
valid = pd.read_csv("data/monthly/valid.csv")
test = pd.read_csv("data/monthly/test.csv")

model = lgb.LGBMRegressor(
    objective="regression_l1",
    metric="mae",
    n_estimators=2000,
    learning_rate=0.03,
    num_leaves=15,
    min_child_samples=50,
    random_state=42,
    n_jobs=4,
    verbosity=-1
)

model.fit(
    train[features], train[target],
    sample_weight=train["days_left"],
    eval_set=[(valid[features], valid[target])],
    eval_sample_weight=[valid["days_left"]],
    callbacks=[
        lgb.early_stopping(100, first_metric_only=True),
        lgb.log_evaluation(100)
    ]
)

def predict_total(frame):
    remaining_mean = np.maximum(model.predict(frame[features]), 0)
    return frame["month_to_date"].to_numpy() + (
        remaining_mean * frame["days_left"].to_numpy()
    )

def energy_jd(kwh):
    x = np.maximum(np.asarray(kwh, dtype=float), 0)
    return np.round(
        np.minimum(x, 1000) * 0.120
        + np.maximum(x - 1000, 0) * 0.150,
        3
    )

# Choose the approach using validation data, before evaluating the test.
valid_model = mean_absolute_error(
    valid["actual_month_total"], predict_total(valid)
)
valid_baseline = mean_absolute_error(
    valid["actual_month_total"], valid["baseline_month_total"]
)
selected = "lightgbm" if valid_model < valid_baseline else "baseline"

print("\nVALIDATION — monthly kWh:")
print(f"Baseline MAE: {valid_baseline:.4f}")
print(f"LightGBM MAE: {valid_model:.4f}")
print("Selected using validation:", selected)

pred = predict_total(test)
actual = test["actual_month_total"]
baseline = test["baseline_month_total"]

scores = {}
for name, estimate in [("Baseline", baseline), ("LightGBM", pred)]:
    scores[name] = {
        "monthly_kwh_mae": float(mean_absolute_error(actual, estimate)),
        "energy_jd_mae": float(mean_absolute_error(
            energy_jd(actual), energy_jd(estimate)
        ))
    }

print("\nTEST RESULTS:")
for name, result in scores.items():
    print(name)
    print(f"  Monthly kWh MAE: {result['monthly_kwh_mae']:.4f}")
    print(f"  Energy JD MAE:   {result['energy_jd_mae']:.4f}")

out = Path("models/monthly_v1")
out.mkdir(parents=True, exist_ok=True)

model.booster_.save_model(
    str(out / "lightgbm_monthly.txt"),
    num_iteration=model.best_iteration_
)

results = test[[
    "date", "house_id", "day", "actual_month_total",
    "month_to_date", "days_left", "baseline_month_total"
]].copy()
results["predicted_month_total"] = pred
results["selected_prediction"] = (
    pred if selected == "lightgbm" else baseline.to_numpy()
)
results.to_csv(out / "test_predictions.csv", index=False)

metadata = {
    "task": "Month-end forecast at end of days 7, 14, 21, 28",
    "target": target,
    "features": features,
    "dataset": "ESHED-38 version 2, Erbil",
    "selected_using_validation": selected,
    "best_iteration": int(model.best_iteration_),
    "test_scores": scores,
    "bill_scope": "Non-subsidized energy only; excludes other charges",
    "limitations": "Point forecasts only; Jordan transfer not validated"
}

(out / "metadata.json").write_text(
    json.dumps(metadata, indent=2), encoding="utf-8"
)

print("\nSaved model and results in:", out)

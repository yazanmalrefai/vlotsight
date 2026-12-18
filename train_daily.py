from pathlib import Path
import json
import numpy as np
import pandas as pd
import lightgbm as lgb
from sklearn.metrics import mean_absolute_error

features = [
    "lag_1", "lag_7", "mean_7", "mean_30",
    "day_of_week", "month"
]

train = pd.read_csv("data/processed/train.csv")
valid = pd.read_csv("data/processed/valid.csv")
test = pd.read_csv("data/processed/test.csv")

model = lgb.LGBMRegressor(
    objective="regression_l1",
    metric="mae",
    n_estimators=2000,
    learning_rate=0.03,
    num_leaves=31,
    min_child_samples=50,
    random_state=42,
    n_jobs=4,
    verbosity=-1
)

model.fit(
    train[features],
    train["kwh"],
    eval_set=[(valid[features], valid["kwh"])],
    callbacks=[
        lgb.early_stopping(100, first_metric_only=True),
        lgb.log_evaluation(100)
    ]
)

pred = np.maximum(model.predict(test[features]), 0)

scores = {
    "Yesterday baseline MAE": float(
        mean_absolute_error(test["kwh"], test["lag_1"])
    ),
    "7-day average baseline MAE": float(
        mean_absolute_error(test["kwh"], test["mean_7"])
    ),
    "LightGBM MAE": float(
        mean_absolute_error(test["kwh"], pred)
    )
}

print("\nTEST RESULTS — daily kWh:")
for name, value in scores.items():
    print(f"{name}: {value:.4f}")

out = Path("models/daily_v1")
out.mkdir(parents=True, exist_ok=True)

model.booster_.save_model(
    str(out / "lightgbm_daily.txt"),
    num_iteration=model.best_iteration_
)

metadata = {
    "task": "One-day-ahead consumption forecast",
    "evaluation": "Rolling daily forecasts using observed previous days",
    "dataset": "ESHED-38 version 2, Erbil",
    "features": features,
    "best_iteration": int(model.best_iteration_),
    "test_metrics_kwh": scores
}

(out / "metadata.json").write_text(
    json.dumps(metadata, indent=2),
    encoding="utf-8"
)

results = test[["date", "house_id", "kwh"]].copy()
results["predicted_kwh"] = pred
results["baseline_7_kwh"] = test["mean_7"]
results.to_csv(out / "test_predictions.csv", index=False)

print("\nSaved model and results in:", out)

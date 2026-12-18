"""Train and evaluate monthly prediction bounds, retaining monthly_v1.

Place beside train_monthly.py in VoltSight_ML and run with .venv Python.
Uses 2020-2023 for training, 2024 for early stopping, and 2025 for evaluation.
5th/95th quantiles target a nominal 90% interval, not a coverage guarantee.
Crossing quantiles are sorted; the interval is widened to include the existing
point forecast. Reported coverage and width describe this final envelope.
This script does not read or update PostgreSQL. ESHED-38 data is from Erbil.
"""

from pathlib import Path
import hashlib
import json
import numpy as np
import pandas as pd
import lightgbm as lgb


ROOT = Path(__file__).resolve().parent
FEATURES = [
    "day", "days_left", "month", "days_in_month", "month_to_date",
    "average_so_far", "recent_mean_7", "recent_mean_30",
]


def forecast_bounds(frame, low_model, high_model, point_model):
    x = frame[FEATURES]
    used = frame["month_to_date"].to_numpy(dtype=float)
    remaining = frame["days_left"].to_numpy(dtype=float)
    q05 = used + np.maximum(low_model.predict(x), 0) * remaining
    q95 = used + np.maximum(high_model.predict(x), 0) * remaining
    point = used + np.maximum(point_model.predict(x), 0) * remaining
    # Include the fixed, previously evaluated point model in the final interval.
    lower = np.minimum(np.minimum(q05, q95), point)
    upper = np.maximum(np.maximum(q05, q95), point)
    if not np.isfinite(np.column_stack([lower, point, upper])).all():
        raise ValueError("Non-finite forecast")
    return lower, point, upper, float(np.mean(q05 > q95))


def main():
    folder = ROOT / "data" / "monthly"
    parts = {
        name: pd.read_csv(folder / f"{name}.csv", parse_dates=["date"])
        for name in ("train", "valid", "test")
    }
    train, valid, test = (parts[name] for name in ("train", "valid", "test"))
    for name, frame in parts.items():
        if frame.empty or frame[FEATURES + ["target_remaining_daily_mean"]].isna().any().any():
            raise ValueError(f"Empty or incomplete split: {name}")
        if (frame["days_left"] <= 0).any():
            raise ValueError("Forecast snapshots must precede month-end")
    if not train["date"].max() < valid["date"].min() <= valid["date"].max() < test["date"].min():
        raise ValueError("Training, validation and test dates overlap")

    point_folder = ROOT / "models" / "monthly_v1"
    meta = json.loads((point_folder / "metadata.json").read_text(encoding="utf-8"))
    if meta["features"] != FEATURES:
        raise ValueError("Point model has a different feature definition")
    point_file = point_folder / "lightgbm_monthly.txt"
    point_model = lgb.Booster(model_file=str(point_file))
    out = ROOT / "models" / "monthly_intervals_v1"
    out.mkdir(parents=True, exist_ok=True)

    quantiles = {}
    iterations = {}
    for label, alpha in (("lower", 0.05), ("upper", 0.95)):
        print(f"\nTraining {label} quantile: {alpha}")
        model = lgb.LGBMRegressor(
            objective="quantile", metric="quantile", alpha=alpha,
            n_estimators=2000, learning_rate=0.03, num_leaves=15,
            min_child_samples=50, random_state=42, n_jobs=4, verbosity=-1,
        )
        model.fit(
            train[FEATURES], train["target_remaining_daily_mean"],
            sample_weight=train["days_left"],
            eval_set=[(valid[FEATURES], valid["target_remaining_daily_mean"])],
            eval_sample_weight=[valid["days_left"]],
            callbacks=[lgb.early_stopping(100, first_metric_only=True), lgb.log_evaluation(100)],
        )
        quantiles[label] = model
        iterations[label] = int(model.best_iteration_)
        model.booster_.save_model(str(out / f"{label}_q{int(alpha*100):02d}.txt"),
                                 num_iteration=model.best_iteration_)

    evaluations = {}
    for split_name, frame in (("validation", valid), ("test", test)):
        lower, point, upper, crossing = forecast_bounds(
            frame, quantiles["lower"], quantiles["upper"], point_model
        )
        actual = frame["actual_month_total"].to_numpy(dtype=float)
        covered = (actual >= lower) & (actual <= upper)
        evaluations[split_name] = {
            "rows": len(frame), "coverage_percent": float(covered.mean()*100),
            "mean_width_kwh": float(np.mean(upper-lower)),
            "raw_quantile_crossing_percent": crossing*100,
        }
        print(f"\n{split_name.upper()} INTERVAL RESULTS")
        print(f"Coverage: {covered.mean()*100:.2f}% (nominal target: 90%, not guaranteed)")
        print(f"Average interval width: {np.mean(upper-lower):.3f} kWh")
        print(f"Raw quantile crossings: {crossing*100:.2f}%")
        per_day = []
        for day in sorted(frame["day"].unique()):
            mask = frame["day"].to_numpy() == day
            row = {"day": int(day), "rows": int(mask.sum()),
                   "coverage_percent": float(covered[mask].mean()*100),
                   "mean_width_kwh": float(np.mean((upper-lower)[mask]))}
            per_day.append(row)
            print(f"  Day {day}: coverage {row['coverage_percent']:.2f}%, "
                  f"width {row['mean_width_kwh']:.3f} kWh")
        evaluations[split_name]["by_day"] = per_day
        result = frame[["date", "house_id", "day", "actual_month_total"]].copy()
        result["kwh_lower"] = lower
        result["predicted_kwh"] = point
        result["kwh_upper"] = upper
        result["actual_inside_interval"] = covered
        result.to_csv(out / f"{split_name}_interval_predictions.csv", index=False)

    artifact_hashes = {
        label: hashlib.sha256((out / filename).read_bytes()).hexdigest()
        for label, filename in (("lower", "lower_q05.txt"), ("upper", "upper_q95.txt"))
    }
    report = {
        "task": "Month-end consumption interval at end of days 7,14,21,28",
        "features": FEATURES, "dataset": "ESHED-38 v2, Erbil",
        "lower_alpha": 0.05, "upper_alpha": 0.95, "nominal_coverage": 0.90,
        "postprocessing": "Clip negative remaining use; sort bounds; include fixed point forecast",
        "coverage_guarantee": False, "jordan_validated": False,
        "point_model_sha256": hashlib.sha256(point_file.read_bytes()).hexdigest(),
        "quantile_model_sha256": artifact_hashes,
        "best_iterations": iterations, "evaluation": evaluations,
        "limitations": "2024 used for early stopping. Repeated house/month snapshots are correlated. "
                       "Metrics are empirical row-level coverage, not independent-sample guarantees. "
                       "These intervals are not yet integrated with database saving or anomaly alerts.",
    }
    (out / "metadata.json").write_text(json.dumps(report, indent=2), encoding="utf-8")
    print("\nSaved interval models and evaluation:", out)
    print("Point model and PostgreSQL records were not changed.")


if __name__ == "__main__":
    main()

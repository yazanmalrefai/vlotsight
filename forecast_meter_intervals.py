"""VoltSight monthly forecast WITH prediction bounds integration demo.

Usage from C:\\Users\\pc\\VoltSight_ML:
  .venv\\Scripts\\python.exe forecast_meter_intervals.py --meter SEED-JO-2026-12 --as-of 2026-10-14
Add --save to commit the forecast and tier lines.

Scope: simulated NON_SUBSIDIZED meters, explicit SEED tariff, energy component
only. Published test performance is on ESHED-38 (Erbil), not Jordanian homes.
Quantile bounds use the evaluated 5th/95th envelope including the point forecast.
Coverage is empirical, not guaranteed. Does not activate
the model or tariff. No credentials are stored. Never overwrites a saved bill.

The current schema has no forecast-as-of column. To preserve provenance, this
demo permits one matching result per meter/model/tariff/month. A different
snapshot for the same month is rejected; add snapshot versioning before using
this as a production service.
"""

import argparse
import calendar
from datetime import date, timedelta, datetime, timezone
from decimal import Decimal, ROUND_HALF_UP
import getpass
import hashlib
import json
from pathlib import Path


FEATURES = [
    "day", "days_left", "month", "days_in_month", "month_to_date",
    "average_so_far", "recent_mean_7", "recent_mean_30",
]
TARIFF_NAME = "SEED-JO-RESIDENTIAL-2026-V1"
ROOT = Path(__file__).resolve().parent


def decimal3(value):
    result = Decimal(str(value))
    if not result.is_finite():
        raise ValueError("Non-finite numeric value")
    return result.quantize(Decimal("0.001"), rounding=ROUND_HALF_UP)


def make_features(rows, as_of):
    """Use observations available at the END of as_of only."""
    expected = [as_of - timedelta(days=i) for i in range(29, -1, -1)]
    if [r[0] for r in rows] != expected:
        raise ValueError("Need exactly 30 consecutive daily observations ending on --as-of")
    values = [Decimal(str(r[1])) for r in rows]
    if any(not x.is_finite() or x < 0 for x in values):
        raise ValueError("Daily consumption must be finite and non-negative")
    month_start = as_of.replace(day=1)
    used = sum((x for (day, _), x in zip(rows, values) if day >= month_start), Decimal(0))
    days = calendar.monthrange(as_of.year, as_of.month)[1]
    if as_of.day not in (7, 14, 21, 28) or as_of.day >= days:
        raise ValueError("This model was evaluated at days 7, 14, 21, 28, excluding month-end")
    return {
        "day": as_of.day, "days_left": days - as_of.day,
        "month": as_of.month, "days_in_month": days,
        "month_to_date": float(used), "average_so_far": float(used / as_of.day),
        "recent_mean_7": float(sum(values[-7:]) / 7),
        "recent_mean_30": float(sum(values) / 30),
    }


def calculate_lines(kwh, tiers):
    """Progressive tiers from DB; validate contiguous coverage before billing."""
    if kwh < 0:
        raise ValueError("Negative forecast")
    if not tiers:
        raise ValueError("Missing tariff tiers")
    cursor = Decimal(0)
    lines = []
    for index, (tier_no, lower, upper, rate) in enumerate(tiers):
        if cursor is None or lower != cursor:
            raise ValueError("Tariff tiers have a gap or overlap")
        if rate < 0 or (upper is not None and upper <= lower):
            raise ValueError("Invalid tariff range or rate")
        cursor = upper
        portion = max(min(kwh, upper if upper is not None else kwh) - lower, Decimal(0))
        if portion > 0:
            lines.append((len(lines) + 1, tier_no, portion, rate, decimal3(portion * rate / 1000)))
    if cursor is not None and kwh > cursor:
        raise ValueError("Tariff does not cover forecast")
    if sum((r[2] for r in lines), Decimal(0)) != kwh:
        raise ValueError("Bill-line consumption mismatch")
    return lines, sum((r[4] for r in lines), Decimal(0))


def run(args):
    import pandas as pd
    import lightgbm as lgb
    import psycopg

    folder = ROOT / "models" / "monthly_v1"
    metadata = json.loads((folder / "metadata.json").read_text(encoding="utf-8"))
    if metadata["features"] != FEATURES:
        raise ValueError("Model feature list differs from this script")
    model_file = folder / "lightgbm_monthly.txt"
    model_hash = hashlib.sha256(model_file.read_bytes()).hexdigest()
    model_name = "VoltSight_monthly_v1_" + model_hash[:12]
    model = lgb.Booster(model_file=str(model_file))
    interval_folder = ROOT / "models" / "monthly_intervals_v1"
    interval_meta = json.loads((interval_folder / "metadata.json").read_text(encoding="utf-8"))
    if interval_meta["features"] != FEATURES or interval_meta["point_model_sha256"] != model_hash:
        raise ValueError("Interval models were evaluated with a different point model or features")
    lower_file = interval_folder / "lower_q05.txt"
    upper_file = interval_folder / "upper_q95.txt"
    hashes = {
        "point": model_hash,
        "lower": hashlib.sha256(lower_file.read_bytes()).hexdigest(),
        "upper": hashlib.sha256(upper_file.read_bytes()).hexdigest(),
    }
    for label in ("lower", "upper"):
        if hashes[label] != interval_meta["quantile_model_sha256"][label]:
            raise ValueError("Interval model digest does not match its evaluation metadata")
    bundle_hash = hashlib.sha256(json.dumps(hashes, sort_keys=True).encode()).hexdigest()
    bundle_name = "VoltSight_monthly_range_v1_" + bundle_hash[:12]
    lower_model = lgb.Booster(model_file=str(lower_file))
    upper_model = lgb.Booster(model_file=str(upper_file))
    bundle_info = {
        "dataset": "ESHED-38 v2, Erbil", "bundle_sha256": bundle_hash,
        "artifact_sha256": hashes, "features": FEATURES,
        "nominal_coverage": interval_meta["nominal_coverage"],
        "interval_evaluation": interval_meta["evaluation"],
        "interval_postprocessing": interval_meta["postprocessing"],
        "bill_metric_scope": "Point-model MAE, non-subsidized energy only",
        "jordan_validated": False,
    }
    password = getpass.getpass("PostgreSQL password: ")

    result = None
    with psycopg.connect(
        host="localhost", port=5432, dbname="voltsight", user="postgres",
        password=password, connect_timeout=10,
    ) as conn:
        # Snapshot history and billing configuration together for this operation.
        with conn.cursor() as cur:
            cur.execute("SET TRANSACTION ISOLATION LEVEL REPEATABLE READ")
            if not args.save:
                cur.execute("SET TRANSACTION READ ONLY")
            else:
                cur.execute("SELECT pg_advisory_xact_lock(781234569)")
            cur.execute("""
                SELECT meter_id, category_code, is_simulated FROM public.meter
                WHERE meter_number=%s
            """, (args.meter,))
            meters = cur.fetchall()
            if len(meters) != 1:
                raise ValueError("Meter number must identify exactly one meter")
            meter_id, category, simulated = meters[0]
            if category != "NON_SUBSIDIZED" or not simulated:
                raise ValueError("Demo supports simulated NON_SUBSIDIZED meters only")

            cur.execute("SELECT model_id, training_dataset FROM public.model_version WHERE name=%s", (model_name,))
            models = cur.fetchall()
            if len(models) != 1:
                raise ValueError("Register this model file before using the script")
            model_id, description = models[0]
            if json.loads(description).get("model_sha256") != model_hash:
                raise ValueError("Registered model digest does not match model file")
            point_model_id = model_id
            cur.execute("SELECT model_id, training_dataset FROM public.model_version WHERE name=%s", (bundle_name,))
            bundles = cur.fetchall()
            if len(bundles) > 1:
                raise ValueError("Duplicate registered interval bundle")
            model_id = bundles[0][0] if bundles else None
            if bundles and json.loads(bundles[0][1]).get("bundle_sha256") != bundle_hash:
                raise ValueError("Registered interval bundle digest mismatch")
            if model_id is None and args.save:
                trained_at = datetime.fromtimestamp(
                    max(f.stat().st_mtime for f in (model_file, lower_file, upper_file)), timezone.utc
                )
                cur.execute("""
                    INSERT INTO public.model_version
                    (name,algorithm,training_dataset,trained_at,mae_jd,is_active)
                    VALUES (%s,%s,%s,%s,%s,FALSE) RETURNING model_id
                """, (
                    bundle_name, "LightGBM point + q05/q95 envelope",
                    json.dumps(bundle_info), trained_at,
                    metadata["test_scores"]["LightGBM"]["energy_jd_mae"],
                ))
                model_id = cur.fetchone()[0]

            cur.execute("""
                SELECT day, kwh FROM public.daily_consumption
                WHERE meter_id=%s AND day BETWEEN %s AND %s ORDER BY day
            """, (meter_id, args.as_of - timedelta(days=29), args.as_of))
            features = make_features(cur.fetchall(), args.as_of)
            predicted_mean = float(model.predict(pd.DataFrame([features])[FEATURES])[0])
            if not Decimal(str(predicted_mean)).is_finite():
                raise ValueError("Non-finite model output")
            total_kwh = decimal3(
                features["month_to_date"] + max(predicted_mean, 0) * features["days_left"]
            )

            x = pd.DataFrame([features])[FEATURES]
            raw_lower = float(lower_model.predict(x)[0])
            raw_upper = float(upper_model.predict(x)[0])
            if not all(Decimal(str(n)).is_finite() for n in (raw_lower, raw_upper)):
                raise ValueError("Non-finite interval output")
            candidate_lower = decimal3(features["month_to_date"] + max(raw_lower, 0)*features["days_left"])
            candidate_upper = decimal3(features["month_to_date"] + max(raw_upper, 0)*features["days_left"])
            lower_kwh, upper_kwh = min(candidate_lower, candidate_upper, total_kwh), max(candidate_lower, candidate_upper, total_kwh)

            cur.execute("""
                SELECT version_id, effective_from, effective_to FROM public.tariff_version WHERE name=%s
            """, (TARIFF_NAME,))
            tariffs = cur.fetchall()
            if len(tariffs) != 1:
                raise ValueError("Expected exactly one explicitly named seed tariff")
            version_id, effective_from, effective_to = tariffs[0]
            start = args.as_of.replace(day=1)
            end = args.as_of.replace(day=features["days_in_month"])
            if effective_from > start or (effective_to is not None and effective_to <= end):
                raise ValueError("Tariff does not cover the entire forecast month")
            cur.execute("""
                SELECT tier_no, lower_kwh, upper_kwh, rate_fils FROM public.tariff_tier
                WHERE version_id=%s AND category_code=%s ORDER BY tier_no
            """, (version_id, category))
            tiers = cur.fetchall()
            lines, total_jd = calculate_lines(total_kwh, tiers)
            _, lower_jd = calculate_lines(lower_kwh, tiers)
            _, upper_jd = calculate_lines(upper_kwh, tiers)
            result = {
                "meter_number": args.meter, "as_of": str(args.as_of),
                "model_id": model_id, "point_model_id": point_model_id,
                "model_bundle": bundle_name, "month_to_date_kwh": features["month_to_date"],
                "kwh_lower": str(lower_kwh), "kwh_upper": str(upper_kwh),
                "energy_jd_lower": str(lower_jd), "energy_jd_upper": str(upper_jd),
                "nominal_interval_coverage": interval_meta["nominal_coverage"],
                "erbil_test_coverage_percent": interval_meta["evaluation"]["test"]["coverage_percent"],
                "coverage_guaranteed": False,
                "predicted_month_kwh": str(total_kwh), "energy_only_jd": str(total_jd),
                "saved": args.save, "scope": "Synthetic integration demo; non-subsidized energy only",
            }

            if args.save:
                key = (meter_id, version_id, model_id, start, end)
                cur.execute("""
                    SELECT bill_id, total_kwh, total_jd, kwh_lower, kwh_upper FROM public.bill_estimate
                    WHERE meter_id=%s AND version_id=%s AND model_id=%s
                      AND period_start=%s AND period_end=%s AND is_projection=TRUE
                """, key)
                existing = cur.fetchall()
                if existing:
                    if len(existing) != 1 or existing[0][1:] != (total_kwh, total_jd, lower_kwh, upper_kwh):
                        raise ValueError("A different forecast already exists for this month; snapshot versioning is required")
                    bill_id = existing[0][0]
                    cur.execute("""
                        SELECT line_no,tier_no,kwh,rate_fils,amount_jd FROM public.bill_line
                        WHERE bill_id=%s ORDER BY line_no
                    """, (bill_id,))
                    if cur.fetchall() != lines:
                        raise ValueError("Existing bill breakdown differs; no rows were changed")
                    result["action"] = "Reused identical saved forecast; no duplicate"
                else:
                    cur.execute("""
                        INSERT INTO public.bill_estimate
                        (meter_id,version_id,model_id,period_start,period_end,total_kwh,
                         deduction_jd,total_jd,is_projection,kwh_lower,kwh_upper)
                        VALUES (%s,%s,%s,%s,%s,%s,0,%s,TRUE,%s,%s) RETURNING bill_id
                    """, (*key, total_kwh, total_jd, lower_kwh, upper_kwh))
                    bill_id = cur.fetchone()[0]
                    cur.executemany("""
                        INSERT INTO public.bill_line
                        (bill_id,line_no,tier_no,kwh,rate_fils,amount_jd)
                        VALUES (%s,%s,%s,%s,%s,%s)
                    """, [(bill_id, *line) for line in lines])
                    result["action"] = "Inserted forecast and tier lines"
                result["bill_id"] = bill_id
    # Report saving only after the connection context has committed successfully.
    print(json.dumps(result, indent=2, ensure_ascii=False))


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--meter", required=True)
    parser.add_argument("--as-of", required=True, type=date.fromisoformat)
    parser.add_argument("--save", action="store_true")
    args = parser.parse_args()
    try:
        run(args)
    except Exception as exc:
        parser.exit(1, f"Forecast failed; no new database changes committed: {exc}\n")

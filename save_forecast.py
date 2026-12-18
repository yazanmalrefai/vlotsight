from pathlib import Path
from datetime import date
from decimal import Decimal, ROUND_HALF_UP
import calendar
import getpass
import hashlib
import json
import psycopg

folder = Path("models/monthly_v1")
preview = json.loads(
    (folder / "db_forecast_preview.json").read_text(encoding="utf-8")
)

digest = hashlib.sha256(
    (folder / "lightgbm_monthly.txt").read_bytes()
).hexdigest()
model_name = "VoltSight_monthly_v1_" + digest[:12]

as_of = date.fromisoformat(preview["as_of"])
period_start = as_of.replace(day=1)
period_end = as_of.replace(
    day=calendar.monthrange(as_of.year, as_of.month)[1]
)

def rounded(value):
    return Decimal(str(value)).quantize(
        Decimal("0.001"), rounding=ROUND_HALF_UP
    )

kwh = rounded(preview["predicted_month_kwh"])
if not kwh.is_finite() or kwh < rounded(preview["month_to_date_kwh"]):
    raise ValueError("Invalid forecast")

password = getpass.getpass("PostgreSQL password: ")

with psycopg.connect(
    host="localhost", port=5432,
    dbname="voltsight", user="postgres",
    password=password, connect_timeout=10
) as conn:
    with conn.cursor() as cur:
        cur.execute("SELECT pg_advisory_xact_lock(781234569)")

        cur.execute("""
            SELECT meter_id FROM public.meter
            WHERE meter_id=%s AND meter_number=%s
              AND category_code='NON_SUBSIDIZED'
              AND is_simulated=TRUE
        """, (preview["meter_id"], preview["meter_number"]))
        if cur.fetchone() is None:
            raise ValueError("Simulated non-subsidized meter not found")

        cur.execute("""
            SELECT model_id FROM public.model_version WHERE name=%s
        """, (model_name,))
        models = cur.fetchall()
        if len(models) != 1:
            raise ValueError("Expected one registered model")
        model_id = models[0][0]

        # Explicit test tariff; this does not activate it.
        cur.execute("""
            SELECT version_id FROM public.tariff_version
            WHERE name='SEED-JO-RESIDENTIAL-2026-V1'
        """)
        versions = cur.fetchall()
        if len(versions) != 1:
            raise ValueError("Expected one seed tariff")
        version_id = versions[0][0]

        cur.execute("""
            SELECT tier_no, lower_kwh, upper_kwh, rate_fils
            FROM public.tariff_tier
            WHERE version_id=%s AND category_code='NON_SUBSIDIZED'
            ORDER BY tier_no
        """, (version_id,))

        lines = []
        for tier, lower, upper, rate in cur.fetchall():
            portion = max(
                min(kwh, upper if upper is not None else kwh) - lower,
                Decimal(0)
            )
            if portion > 0:
                amount = rounded(portion * rate / Decimal(1000))
                lines.append((tier, portion, rate, amount))

        if sum((line[1] for line in lines), Decimal(0)) != kwh:
            raise ValueError("Tariff tiers do not cover the forecast")

        total_jd = sum((line[3] for line in lines), Decimal(0))

        cur.execute("""
            SELECT bill_id, total_kwh, total_jd
            FROM public.bill_estimate
            WHERE meter_id=%s AND version_id=%s AND model_id=%s
              AND period_start=%s AND period_end=%s
              AND is_projection=TRUE
        """, (
            preview["meter_id"], version_id, model_id,
            period_start, period_end
        ))
        existing = cur.fetchall()

        if existing:
            if len(existing) != 1 or existing[0][1:] != (kwh, total_jd):
                raise ValueError("A different forecast already exists")
            bill_id = existing[0][0]
            print("Same forecast already saved; no duplicate created.")
        else:
            cur.execute("""
                INSERT INTO public.bill_estimate
                    (meter_id, version_id, model_id,
                     period_start, period_end, total_kwh,
                     deduction_jd, total_jd, is_projection)
                VALUES (%s,%s,%s,%s,%s,%s,0,%s,TRUE)
                RETURNING bill_id
            """, (
                preview["meter_id"], version_id, model_id,
                period_start, period_end, kwh, total_jd
            ))
            bill_id = cur.fetchone()[0]

            cur.executemany("""
                INSERT INTO public.bill_line
                    (bill_id,line_no,tier_no,kwh,rate_fils,amount_jd)
                VALUES (%s,%s,%s,%s,%s,%s)
            """, [
                (bill_id, number, tier, portion, rate, amount)
                for number, (tier, portion, rate, amount)
                in enumerate(lines, start=1)
            ])
            print("Forecast inserted.")

print("Saved successfully.")
print("Bill ID:", bill_id)
print("Model ID:", model_id)
print("Predicted consumption:", kwh, "kWh")
print("Energy-only estimate:", total_jd, "JD")
print("Synthetic integration example; tariff remains a test draft.")

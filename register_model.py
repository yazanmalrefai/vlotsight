from pathlib import Path
from datetime import datetime, timezone
import hashlib
import json
import getpass
import psycopg

folder = Path("models/monthly_v1")
model_file = folder / "lightgbm_monthly.txt"
metadata = json.loads(
    (folder / "metadata.json").read_text(encoding="utf-8")
)

digest = hashlib.sha256(model_file.read_bytes()).hexdigest()
name = "VoltSight_monthly_v1_" + digest[:12]
mae = metadata["test_scores"]["LightGBM"]["energy_jd_mae"]
trained_at = datetime.fromtimestamp(
    model_file.stat().st_mtime, tz=timezone.utc
)

description = json.dumps({
    "dataset": "ESHED-38 version 2",
    "doi": "10.17632/dkts3x2yh5.2",
    "model_sha256": digest,
    "metric_scope": "Test MAE in JD; non-subsidized energy only",
    "task": "Month-end consumption forecast",
    "jordan_validation": False
})

password = getpass.getpass("PostgreSQL password: ")

with psycopg.connect(
    host="localhost", port=5432,
    dbname="voltsight", user="postgres",
    password=password, connect_timeout=10
) as conn:
    with conn.cursor() as cur:
        cur.execute("SELECT pg_advisory_xact_lock(781234568)")
        cur.execute(
            "SELECT model_id FROM public.model_version WHERE name=%s",
            (name,)
        )
        existing = cur.fetchone()

        if existing:
            model_id = existing[0]
            print("Model already registered.")
        else:
            cur.execute("""
                INSERT INTO public.model_version
                    (name, algorithm, training_dataset,
                     trained_at, mae_jd, is_active)
                VALUES (%s, %s, %s, %s, %s, FALSE)
                RETURNING model_id
            """, (
                name, "LightGBM - monthly forecast",
                description, trained_at, mae
            ))
            model_id = cur.fetchone()[0]
            print("Model registered.")

print("Model ID:", model_id)
print("Name:", name)
print("Test energy-bill MAE:", round(mae, 4), "JD")
print("Saved successfully; model remains inactive.")

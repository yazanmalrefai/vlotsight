# VoltSight AI model

This folder trains the model that forecasts a meter's month-end consumption.

The backend does **not** run this Python code. It reads the trained model files
(`.txt`) and makes the predictions itself in C#. Python is only needed to train
a new model.

## Folder contents

| File | Purpose |
| --- | --- |
| `prepare_monthly.py` | Builds the training rows from the clean daily data (snapshots at days 7, 14, 21, 28) |
| `train_monthly.py` | Trains the point model (expected value) and saves `models/monthly_v1/` |
| `train_monthly_intervals.py` | Trains the low (5%) and high (95%) models and saves `models/monthly_intervals_v1/` |
| `predict_example.py` | Forecasts one test row, to check that the model works |
| `models/monthly_v1/` | `lightgbm_monthly.txt` (point model), `metadata.json`, test results |
| `models/monthly_intervals_v1/` | `lower_q05.txt`, `upper_q95.txt`, `metadata.json`, validation and test results |
| `requirements.txt` | Python packages and versions |

## The model

- **Algorithm:** LightGBM (gradient-boosted decision trees).
- **Predicts:** the average kWh per day for the rest of the month.
  Month total = kWh used so far + kWh per day × days left.
- **Inputs (8, in this order):** `day`, `days_left`, `month`, `days_in_month`,
  `month_to_date`, `average_so_far`, `recent_mean_7`, `recent_mean_30`.
- **Data split by date:** train 2020–2023, validation 2024, test 2025.

| Test result (2025) | LightGBM | Daily average baseline |
| --- | --- | --- |
| Month-end consumption MAE | 46.5 kWh | 48.1 kWh |
| Month-end energy bill MAE | 5.96 JD | 6.24 JD |
| Low–high range coverage (target 90%) | 89.6% | — |

**Limit:** the data comes from homes in Erbil, Iraq. The model is not yet
validated with Jordanian homes.

## Dataset

ESHED-38: *Erbil Smart Home Energy Dataset – 38 houses*, version 2 (2020–2025).
It is public, so it is not stored in this repo. Download it from its official
page and put the Excel file in:

```
AI-Model/data/raw/ESHED-38(2020-2025).xlsx
```

The `data/` folder is ignored by git.

## Train a new model

```bash
cd AI-Model
python -m venv .venv
.venv\Scripts\activate          # Windows
pip install -r requirements.txt

# 1. Clean data -> data/processed/eshed38_clean.csv  (columns: date, house_id, kwh)
# 2. Training rows -> data/monthly/train.csv, valid.csv, test.csv
python prepare_monthly.py
# 3. Point model -> models/monthly_v1/
python train_monthly.py
# 4. Low / high models -> models/monthly_intervals_v1/
python train_monthly_intervals.py
# 5. Optional check
python predict_example.py
```

Step 1 turns the Excel file into one row per house per day with its total kWh.
Its script is not in this folder yet.

## Put a new model in the backend

1. Make a new folder, for example
   `backend/voltsigtInfra/ForecastModels/lightgbm_monthly_v2/`.
2. Copy the files into it with these names:

   | From | To |
   | --- | --- |
   | `models/monthly_v1/lightgbm_monthly.txt` | `point.txt` |
   | `models/monthly_intervals_v1/lower_q05.txt` | `lower.txt` |
   | `models/monthly_intervals_v1/upper_q95.txt` | `upper.txt` |

3. Rebuild the backend.
4. Register and activate the model under the folder name, with
   `POST /api/admin/models` and `POST /api/admin/models/{modelId}/activate`,
   or with a copy of `backend/database/register_forecast_model.sql`.

The 8 inputs must stay the same and in the same order, because the backend
(`LightGbmForecastModel.cs`) sends them in that order.

The model in use now, `lightgbm_monthly_v1`, is these same files.

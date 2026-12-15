# Forecast models

Each folder is one model version. The folder name is the `name` of the version in the database.

| File | Predicts |
|---|---|
| `point.txt` | the average daily kWh of the remaining days of the month |
| `lower.txt` | the same, low estimate (5 % quantile) |
| `upper.txt` | the same, high estimate (95 % quantile) |

The files are LightGBM text models (`Booster.save_model`), trained with the Python project. The API reads them directly and does not need Python.

Every model must use exactly these 8 inputs, in this order: `day`, `days_left`, `month`, `days_in_month`, `month_to_date`, `average_so_far`, `recent_mean_7`, `recent_mean_30`.

## Adding a version

1. Put the 3 files in a new folder, e.g. `lightgbm_monthly_v2`. Never change the files of an existing version.
2. Publish the API.
3. Register the name with `POST /api/admin/models`, then activate it.

## lightgbm_monthly_v1

Trained on the ESHED-38 data set (38 homes in Erbil, 2020 to 2023). Average error on the 2025 test data: 46.5 kWh and 5.961 JD per month. It has not been validated with Jordanian homes.

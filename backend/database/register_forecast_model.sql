-- Registers and activates the forecast model that comes with the API (voltsigtInfra/ForecastModels/lightgbm_monthly_v1).
-- Run once in the voltsight database, AFTER create_voltsight_schema.sql. Without it, forecasts use the daily average.
-- Safe to run again, and it does not change which model is active when there already is one.
-- (An administrator can do the same through the API.)
INSERT INTO public.model_version (name, algorithm, training_dataset, mae_jd, is_active)
SELECT 'lightgbm_monthly_v1', 'LightGBM (point + low/high quantiles)',
       'ESHED-38 v2: 38 homes in Erbil, 2020-2023. Not validated with Jordanian homes.', 5.961,
       NOT EXISTS (SELECT 1 FROM public.model_version WHERE is_active)
WHERE NOT EXISTS (SELECT 1 FROM public.model_version WHERE name = 'lightgbm_monthly_v1');

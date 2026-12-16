-- The 20 newest bill forecasts of simulated meters.
-- model_name is empty when the forecast was made with the daily average and not with the model.
SELECT
    b.bill_id,
    m.meter_number,
    mv.name AS model_name,
    b.period_start,
    b.period_end,
    b.total_kwh,
    b.total_jd,
    b.is_projection
FROM public.bill_estimate b
JOIN public.meter m ON m.meter_id = b.meter_id
LEFT JOIN public.model_version mv ON mv.model_id = b.model_id
WHERE b.is_projection
  AND m.is_simulated
ORDER BY b.period_start DESC, b.bill_id DESC
LIMIT 20;

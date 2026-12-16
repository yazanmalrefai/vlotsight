-- The 20 newest bill forecasts of simulated meters, with the lowest and highest expected kWh.
SELECT
    b.bill_id,
    b.model_id,
    b.period_start,
    b.period_end,
    b.kwh_lower,
    b.total_kwh AS predicted_kwh,
    b.kwh_upper,
    b.total_jd,
    b.is_projection
FROM public.bill_estimate b
JOIN public.meter m ON m.meter_id = b.meter_id
WHERE b.is_projection
  AND m.is_simulated
ORDER BY b.period_start DESC, b.bill_id DESC
LIMIT 20;

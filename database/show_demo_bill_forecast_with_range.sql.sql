SELECT
    bill_id,
    model_id,
    period_start,
    period_end,
    kwh_lower,
    total_kwh AS predicted_kwh,
    kwh_upper,
    total_jd,
    is_projection
FROM public.bill_estimate
WHERE bill_id = 57;
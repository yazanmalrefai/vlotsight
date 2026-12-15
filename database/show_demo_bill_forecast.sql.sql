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
JOIN public.model_version mv ON mv.model_id = b.model_id
WHERE b.bill_id = 56;
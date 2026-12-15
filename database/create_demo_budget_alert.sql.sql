DO $$
DECLARE
    forecast RECORD;
    budget NUMERIC := 60.000;
    rule_key BIGINT;
    alert_key BIGINT;
BEGIN
    PERFORM pg_advisory_xact_lock(781234570);

    SELECT b.bill_id, b.meter_id, b.total_jd, m.user_id
    INTO STRICT forecast
    FROM public.bill_estimate b
    JOIN public.meter m ON m.meter_id = b.meter_id
    WHERE b.bill_id = 57
      AND b.is_projection = TRUE
      AND m.is_simulated = TRUE;

    IF forecast.total_jd > budget THEN
        SELECT rule_id INTO rule_key
        FROM public.alert_rule
        WHERE meter_id = forecast.meter_id
          AND rule_type = 'SEED_FORECAST_BUDGET_JD'
          AND threshold_value = budget
        ORDER BY rule_id
        LIMIT 1;

        IF rule_key IS NULL THEN
            INSERT INTO public.alert_rule
                (meter_id, rule_type, threshold_value, is_active)
            VALUES
                (forecast.meter_id,
                 'SEED_FORECAST_BUDGET_JD', budget, FALSE)
            RETURNING rule_id INTO rule_key;
        END IF;

        SELECT alert_id INTO alert_key
        FROM public.alert
        WHERE rule_id = rule_key
          AND alert_type = 'SEED_BUDGET_BILL_57'
        ORDER BY alert_id
        LIMIT 1;

        IF alert_key IS NULL THEN
            INSERT INTO public.alert
                (rule_id, alert_type, observed_value,
                 expected_value, triggered_at)
            VALUES
                (rule_key, 'SEED_BUDGET_BILL_57',
                 forecast.total_jd, budget, CURRENT_TIMESTAMP)
            RETURNING alert_id INTO alert_key;
        END IF;

        INSERT INTO public.notification
            (user_id, alert_id, title, sent_at, is_read)
        VALUES (
            forecast.user_id,
            alert_key,
            format(
                'تنبيه تجريبي: تقدير قيمة الطاقة %s دينار يتجاوز ميزانيتك %s دينار',
                forecast.total_jd, budget
            ),
            NULL,
            FALSE
        )
        ON CONFLICT (alert_id) DO NOTHING;
    END IF;
END $$;

SELECT
    n.notification_id,
    n.title,
    a.observed_value AS predicted_jd,
    a.expected_value AS budget_jd,
    n.is_read
FROM public.notification n
JOIN public.alert a ON a.alert_id = n.alert_id
JOIN public.alert_rule r ON r.rule_id = a.rule_id
JOIN public.bill_estimate b ON b.meter_id = r.meter_id
WHERE b.bill_id = 57
  AND a.alert_type = 'SEED_BUDGET_BILL_57';
-- Demo: creates the same budget alert that the backend creates (rule BUDGET_JD, alert BUDGET_FORECAST).
-- The app reads it like a real alert. Normally the backend does this by itself after every new reading.
--
-- It uses the newest forecast of the current month that belongs to a simulated meter. So first, in the app:
--   1. add a simulated meter, 2. add readings, 3. open the forecast screen (this saves the forecast).
-- Safe to run again: the same alert is created only once per month.
DO $$
DECLARE
    new_budget CONSTANT NUMERIC := 60.000;   -- JD, used only when the meter has no budget rule yet
    month_start CONSTANT DATE := date_trunc('month', CURRENT_TIMESTAMP AT TIME ZONE 'Asia/Amman')::date;
    forecast RECORD;
    budget_rule RECORD;
    alert_key BIGINT;
BEGIN
    SELECT b.bill_id, b.meter_id, b.total_jd, m.user_id
    INTO forecast
    FROM public.bill_estimate b
    JOIN public.meter m ON m.meter_id = b.meter_id
    WHERE b.is_projection
      AND b.period_start = month_start
      AND m.is_simulated
    ORDER BY b.bill_id DESC
    LIMIT 1;

    IF NOT FOUND THEN
        RAISE NOTICE 'No forecast of this month for a simulated meter. Nothing was created.';
        RETURN;
    END IF;

    -- The backend locks the meter row too, so both never create the same rule or alert.
    PERFORM 1 FROM public.meter WHERE meter_id = forecast.meter_id FOR UPDATE;

    -- A meter has at most one rule of each type.
    SELECT rule_id, threshold_value, is_active
    INTO budget_rule
    FROM public.alert_rule
    WHERE meter_id = forecast.meter_id
      AND rule_type = 'BUDGET_JD'
    ORDER BY rule_id
    LIMIT 1;

    IF NOT FOUND THEN
        INSERT INTO public.alert_rule (meter_id, rule_type, threshold_value, is_active)
        VALUES (forecast.meter_id, 'BUDGET_JD', new_budget, TRUE)
        RETURNING rule_id, threshold_value, is_active INTO budget_rule;
    END IF;

    IF NOT budget_rule.is_active OR forecast.total_jd <= budget_rule.threshold_value THEN
        RAISE NOTICE 'No alert: forecast % JD, budget % JD, rule active: %.',
            forecast.total_jd, budget_rule.threshold_value, budget_rule.is_active;
        RETURN;
    END IF;

    IF EXISTS (
        SELECT 1 FROM public.alert
        WHERE rule_id = budget_rule.rule_id
          AND alert_type = 'BUDGET_FORECAST'
          AND expected_value = budget_rule.threshold_value
          AND triggered_at >= month_start::timestamp AT TIME ZONE 'Asia/Amman'
    ) THEN
        RAISE NOTICE 'This alert already exists for this month.';
        RETURN;
    END IF;

    INSERT INTO public.alert (rule_id, alert_type, observed_value, expected_value)
    VALUES (budget_rule.rule_id, 'BUDGET_FORECAST', forecast.total_jd, budget_rule.threshold_value)
    RETURNING alert_id INTO alert_key;

    -- The app writes its own text from the numbers, in the user's language. This title is only for the table.
    INSERT INTO public.notification (user_id, alert_id, title)
    VALUES (
        forecast.user_id,
        alert_key,
        format('تنبيه تجريبي: تقدير الفاتورة %s دينار يتجاوز ميزانيتك %s دينار',
               forecast.total_jd, budget_rule.threshold_value)
    );
END $$;

-- The budget alerts of simulated meters, newest first.
SELECT
    n.notification_id,
    m.meter_number,
    n.title,
    a.observed_value AS predicted_jd,
    a.expected_value AS budget_jd,
    a.triggered_at,
    n.is_read
FROM public.notification n
JOIN public.alert a ON a.alert_id = n.alert_id
JOIN public.alert_rule r ON r.rule_id = a.rule_id
JOIN public.meter m ON m.meter_id = r.meter_id
WHERE a.alert_type = 'BUDGET_FORECAST'
  AND m.is_simulated
ORDER BY a.triggered_at DESC, a.alert_id DESC;

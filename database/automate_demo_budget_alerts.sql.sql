-- تفعيل قاعدة الميزانية التجريبية السابقة
UPDATE public.alert_rule
SET is_active = TRUE
WHERE rule_type = 'SEED_FORECAST_BUDGET_JD'
  AND threshold_value = 60
  AND meter_id = (
      SELECT meter_id
      FROM public.bill_estimate
      WHERE bill_id = 57
  );

CREATE OR REPLACE FUNCTION public.check_demo_forecast_budget(
    p_bill_id BIGINT
)
RETURNS VOID
LANGUAGE plpgsql
AS $$
DECLARE
    forecast RECORD;
    budget_rule RECORD;
    alert_key BIGINT;
    alert_code TEXT;
BEGIN
    PERFORM pg_advisory_xact_lock(781234570);

    SELECT b.bill_id, b.meter_id, b.total_jd, m.user_id
    INTO forecast
    FROM public.bill_estimate b
    JOIN public.meter m ON m.meter_id = b.meter_id
    WHERE b.bill_id = p_bill_id
      AND b.is_projection = TRUE
      AND m.is_simulated = TRUE;

    IF NOT FOUND THEN
        RETURN;
    END IF;

    FOR budget_rule IN
        SELECT rule_id, threshold_value
        FROM public.alert_rule
        WHERE meter_id = forecast.meter_id
          AND rule_type = 'SEED_FORECAST_BUDGET_JD'
          AND is_active = TRUE
    LOOP
        IF forecast.total_jd > budget_rule.threshold_value THEN
            alert_code := 'SEED_BUDGET_BILL_' || p_bill_id;

            SELECT alert_id INTO alert_key
            FROM public.alert
            WHERE rule_id = budget_rule.rule_id
              AND alert_type = alert_code
            ORDER BY alert_id
            LIMIT 1;

            IF alert_key IS NULL THEN
                INSERT INTO public.alert (
                    rule_id, alert_type,
                    observed_value, expected_value, triggered_at
                )
                VALUES (
                    budget_rule.rule_id, alert_code,
                    forecast.total_jd,
                    budget_rule.threshold_value,
                    CURRENT_TIMESTAMP
                )
                RETURNING alert_id INTO alert_key;
            END IF;

            INSERT INTO public.notification (
                user_id, alert_id, title, sent_at, is_read
            )
            VALUES (
                forecast.user_id,
                alert_key,
                format(
                    'تنبيه تجريبي: تقدير قيمة الطاقة %s دينار يتجاوز الميزانية %s دينار',
                    forecast.total_jd,
                    budget_rule.threshold_value
                ),
                NULL,
                FALSE
            )
            ON CONFLICT (alert_id) DO NOTHING;
        END IF;
    END LOOP;
END;
$$;

CREATE OR REPLACE FUNCTION public.run_demo_budget_check()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    PERFORM public.check_demo_forecast_budget(NEW.bill_id);
    RETURN NEW;
END;
$$;

CREATE OR REPLACE TRIGGER forecast_budget_check
AFTER INSERT OR UPDATE OF total_jd, is_projection
ON public.bill_estimate
FOR EACH ROW
EXECUTE FUNCTION public.run_demo_budget_check();

-- تجربة الفحص مرتين للتأكد من عدم تكرار التنبيه
SELECT public.check_demo_forecast_budget(57);
SELECT public.check_demo_forecast_budget(57);

SELECT COUNT(*) AS notification_count
FROM public.notification n
JOIN public.alert a ON a.alert_id = n.alert_id
JOIN public.alert_rule r ON r.rule_id = a.rule_id
WHERE a.alert_type = 'SEED_BUDGET_BILL_57'
  AND r.rule_type = 'SEED_FORECAST_BUDGET_JD';
  UPDATE public.bill_estimate
SET total_jd = total_jd
WHERE bill_id = 57;

SELECT COUNT(*) AS notification_count
FROM public.notification n
JOIN public.alert a ON a.alert_id = n.alert_id
JOIN public.alert_rule r ON r.rule_id = a.rule_id
WHERE a.alert_type = 'SEED_BUDGET_BILL_57'
  AND r.rule_type = 'SEED_FORECAST_BUDGET_JD';
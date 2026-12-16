-- Replaces automate_demo_budget_alerts.sql.
-- That script added a trigger that created budget alerts inside the database. The backend now does this itself after
-- every new reading, for all meters, so the trigger would only create second alerts of a type the app does not know.
--
-- Run once on every database where the old demo scripts were used. On other databases it changes nothing.
-- No alert is lost: old demo rules and alerts get the types that the backend and the app use.
BEGIN;

-- 1. Remove the trigger and its two functions.
DROP TRIGGER IF EXISTS forecast_budget_check ON public.bill_estimate;
DROP FUNCTION IF EXISTS public.run_demo_budget_check();
DROP FUNCTION IF EXISTS public.check_demo_forecast_budget(BIGINT);

-- 2. Alerts: SEED_BUDGET_BILL_<number> becomes BUDGET_FORECAST.
UPDATE public.alert
SET alert_type = 'BUDGET_FORECAST'
WHERE starts_with(alert_type, 'SEED_BUDGET_BILL_');

-- 3. Rules: SEED_FORECAST_BUDGET_JD becomes BUDGET_JD. A meter may have only one BUDGET_JD rule, so the first demo
--    rule is renamed only if the meter has none yet.
UPDATE public.alert_rule r
SET rule_type = 'BUDGET_JD'
WHERE r.rule_id IN (
        SELECT MIN(rule_id) FROM public.alert_rule
        WHERE rule_type = 'SEED_FORECAST_BUDGET_JD'
        GROUP BY meter_id)
  AND NOT EXISTS (
        SELECT 1 FROM public.alert_rule x
        WHERE x.meter_id = r.meter_id AND x.rule_type = 'BUDGET_JD');

-- 4. Demo rules that are left: move their alerts to the BUDGET_JD rule of the same meter, then delete the empty rules.
UPDATE public.alert a
SET rule_id = (
        SELECT MIN(k.rule_id) FROM public.alert_rule k
        WHERE k.meter_id = old.meter_id AND k.rule_type = 'BUDGET_JD')
FROM public.alert_rule old
WHERE old.rule_id = a.rule_id
  AND old.rule_type = 'SEED_FORECAST_BUDGET_JD';

DELETE FROM public.alert_rule WHERE rule_type = 'SEED_FORECAST_BUDGET_JD';

COMMIT;

-- Check: both numbers must be 0.
SELECT
    (SELECT COUNT(*) FROM public.alert_rule WHERE starts_with(rule_type, 'SEED_')) AS old_rules,
    (SELECT COUNT(*) FROM public.alert WHERE starts_with(alert_type, 'SEED_')) AS old_alerts;

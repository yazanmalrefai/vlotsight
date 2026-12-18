-- VoltSight: run the COMPLETE file in pgAdmin Query Tool connected to voltsight.
-- Compatible with the tables already created in this conversation.
-- Existing tables/data are retained; IF NOT EXISTS is not a general migration tool.
-- All changes are transactional. On error run ROLLBACK before retrying.
-- 23 tables; public.app_user implements the report's USER entity.
BEGIN;

DO $$ BEGIN
    IF current_database() <> 'voltsight' THEN
        RAISE EXCEPTION 'Connect Query Tool to voltsight before running this file';
    END IF;
END $$;

-- 1. Users
CREATE TABLE IF NOT EXISTS public.app_user (
    user_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    full_name VARCHAR(150) NOT NULL,
    email VARCHAR(255) NOT NULL UNIQUE,
    mobile VARCHAR(20) NOT NULL,
    password_hash TEXT NOT NULL,
    role VARCHAR(20) NOT NULL DEFAULT 'USER' CHECK (role IN ('USER','ADMIN')),
    language VARCHAR(2) NOT NULL DEFAULT 'ar' CHECK (language IN ('ar','en')),
    consent_at TIMESTAMPTZ NOT NULL,
    is_active BOOLEAN NOT NULL DEFAULT TRUE
);

-- 2. Governorates
CREATE TABLE IF NOT EXISTS public.governorate (
    gov_code VARCHAR(10) PRIMARY KEY,
    name_en VARCHAR(50) NOT NULL UNIQUE,
    name_ar VARCHAR(50) NOT NULL UNIQUE
);

-- 3. Distribution companies
CREATE TABLE IF NOT EXISTS public.distribution_company (
    company_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    code VARCHAR(20) NOT NULL UNIQUE,
    name VARCHAR(150) NOT NULL
);

-- 4. Subscriber categories
CREATE TABLE IF NOT EXISTS public.subscriber_category (
    category_code VARCHAR(30) PRIMARY KEY,
    name_en VARCHAR(100) NOT NULL UNIQUE,
    name_ar VARCHAR(100) NOT NULL UNIQUE,
    has_fixed_deduction BOOLEAN NOT NULL DEFAULT FALSE,
    apply_ceiling BOOLEAN NOT NULL DEFAULT FALSE
);

-- 5. Meters: the report has no meter-active field, so the limit applies
-- to all subsidized meters belonging to the user.
CREATE TABLE IF NOT EXISTS public.meter (
    meter_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    user_id BIGINT NOT NULL REFERENCES public.app_user(user_id) ON DELETE CASCADE,
    company_id BIGINT NOT NULL REFERENCES public.distribution_company(company_id),
    category_code VARCHAR(30) NOT NULL REFERENCES public.subscriber_category(category_code),
    gov_code VARCHAR(10) NOT NULL REFERENCES public.governorate(gov_code),
    meter_number VARCHAR(50) NOT NULL,
    nickname VARCHAR(100),
    is_simulated BOOLEAN NOT NULL DEFAULT FALSE,
    UNIQUE(company_id, meter_number)
);
CREATE UNIQUE INDEX IF NOT EXISTS one_subsidized_meter_per_user
    ON public.meter(user_id) WHERE category_code = 'SUBSIDIZED';

-- 6. Household profile: at most one profile per meter
CREATE TABLE IF NOT EXISTS public.household_profile (
    meter_id BIGINT PRIMARY KEY REFERENCES public.meter(meter_id) ON DELETE CASCADE,
    occupants INTEGER CHECK (occupants > 0),
    area_m2 NUMERIC(10,2) CHECK (area_m2 > 0),
    has_ac BOOLEAN,
    water_heater_type VARCHAR(50),
    heating_type VARCHAR(50)
);

-- 7. Cumulative meter readings (not consumption differences)
CREATE TABLE IF NOT EXISTS public.reading (
    reading_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    meter_id BIGINT NOT NULL REFERENCES public.meter(meter_id) ON DELETE CASCADE,
    reading_kwh NUMERIC(14,3) NOT NULL CHECK (reading_kwh >= 0),
    reading_at TIMESTAMPTZ NOT NULL,
    source VARCHAR(20) NOT NULL CHECK (source IN ('MANUAL','SIMULATED')),
    is_replacement BOOLEAN NOT NULL DEFAULT FALSE,
    UNIQUE(meter_id, reading_at)
);

-- 8. Daily consumption: composite primary key
CREATE TABLE IF NOT EXISTS public.daily_consumption (
    meter_id BIGINT NOT NULL REFERENCES public.meter(meter_id) ON DELETE CASCADE,
    day DATE NOT NULL,
    kwh NUMERIC(14,3) NOT NULL CHECK (kwh >= 0),
    is_interpolated BOOLEAN NOT NULL DEFAULT FALSE,
    PRIMARY KEY(meter_id, day)
);

-- 9. Shared daily weather
CREATE TABLE IF NOT EXISTS public.weather_daily (
    gov_code VARCHAR(10) NOT NULL REFERENCES public.governorate(gov_code),
    day DATE NOT NULL,
    avg_temp_c NUMERIC(5,2),
    max_temp_c NUMERIC(5,2),
    source VARCHAR(150) NOT NULL,
    PRIMARY KEY(gov_code, day),
    CHECK (max_temp_c >= avg_temp_c)
);

-- 10. Tariff versions: inclusive start, exclusive end; NULL end is open-ended.
CREATE TABLE IF NOT EXISTS public.tariff_version (
    version_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name VARCHAR(150) NOT NULL,
    decision_ref TEXT,
    effective_from DATE NOT NULL,
    effective_to DATE,
    status VARCHAR(20) NOT NULL DEFAULT 'DRAFT'
        CHECK (status IN ('DRAFT','ACTIVE','ARCHIVED')),
    CHECK (effective_to IS NULL OR effective_to > effective_from)
);

-- 11. Tariff tiers: lower exclusive, upper inclusive for billed kWh;
-- the first tier starts at zero. NULL upper_kwh means unlimited.
CREATE TABLE IF NOT EXISTS public.tariff_tier (
    tier_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    version_id BIGINT NOT NULL REFERENCES public.tariff_version(version_id),
    category_code VARCHAR(30) NOT NULL REFERENCES public.subscriber_category(category_code),
    tier_no INTEGER NOT NULL CHECK (tier_no > 0),
    lower_kwh NUMERIC(14,3) NOT NULL CHECK (lower_kwh >= 0),
    upper_kwh NUMERIC(14,3),
    rate_fils NUMERIC(10,3) NOT NULL CHECK (rate_fils >= 0),
    UNIQUE(version_id, category_code, tier_no),
    CHECK (upper_kwh IS NULL OR upper_kwh > lower_kwh)
);

-- 12. Subsidy deductions; historical ranges follow the supplied report.
CREATE TABLE IF NOT EXISTS public.subsidy_deduction (
    deduction_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    version_id BIGINT NOT NULL REFERENCES public.tariff_version(version_id),
    category_code VARCHAR(30) NOT NULL REFERENCES public.subscriber_category(category_code),
    min_kwh NUMERIC(14,3) NOT NULL CHECK (min_kwh >= 0),
    max_kwh NUMERIC(14,3) NOT NULL,
    amount_jd NUMERIC(12,3) NOT NULL CHECK (amount_jd >= 0),
    CHECK (max_kwh >= min_kwh),
    UNIQUE(version_id, category_code, min_kwh, max_kwh)
);

-- 13. Additional charges: FIXED is JD; PERCENT is a percentage (5 = 5%).
CREATE TABLE IF NOT EXISTS public.other_charge (
    charge_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    version_id BIGINT NOT NULL REFERENCES public.tariff_version(version_id),
    name VARCHAR(100) NOT NULL,
    charge_type VARCHAR(20) NOT NULL CHECK (charge_type IN ('FIXED','PERCENT')),
    value NUMERIC(12,3) NOT NULL DEFAULT 0 CHECK (value >= 0),
    UNIQUE(version_id, name)
);

-- 14. Forecasting models; training data stays outside this database.
CREATE TABLE IF NOT EXISTS public.model_version (
    model_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name VARCHAR(150) NOT NULL,
    algorithm VARCHAR(100) NOT NULL,
    training_dataset TEXT,
    trained_at TIMESTAMPTZ,
    mae_jd NUMERIC(12,3) CHECK (mae_jd >= 0),
    is_active BOOLEAN NOT NULL DEFAULT FALSE
);
CREATE UNIQUE INDEX IF NOT EXISTS one_active_model
    ON public.model_version(is_active) WHERE is_active;

-- 15. Bill estimates: model_id may be NULL for the daily-average fallback.
CREATE TABLE IF NOT EXISTS public.bill_estimate (
    bill_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    meter_id BIGINT NOT NULL REFERENCES public.meter(meter_id) ON DELETE CASCADE,
    version_id BIGINT NOT NULL REFERENCES public.tariff_version(version_id),
    model_id BIGINT REFERENCES public.model_version(model_id),
    period_start DATE NOT NULL,
    period_end DATE NOT NULL,
    total_kwh NUMERIC(14,3) NOT NULL CHECK (total_kwh >= 0),
    kwh_lower NUMERIC(14,3) CHECK (kwh_lower >= 0),
    kwh_upper NUMERIC(14,3) CHECK (kwh_upper >= 0),
    deduction_jd NUMERIC(12,3) NOT NULL DEFAULT 0 CHECK (deduction_jd >= 0),
    total_jd NUMERIC(14,3) NOT NULL CHECK (total_jd >= 0),
    is_projection BOOLEAN NOT NULL DEFAULT FALSE,
    CHECK (period_end >= period_start),
    CHECK (is_projection OR model_id IS NULL),
    CHECK ((kwh_lower IS NULL) = (kwh_upper IS NULL)),
    CHECK (kwh_lower IS NULL OR
        (kwh_lower <= total_kwh AND total_kwh <= kwh_upper))
);

-- 16. Tier-by-tier estimate breakdown
CREATE TABLE IF NOT EXISTS public.bill_line (
    bill_id BIGINT NOT NULL REFERENCES public.bill_estimate(bill_id) ON DELETE CASCADE,
    line_no INTEGER NOT NULL CHECK (line_no > 0),
    tier_no INTEGER NOT NULL CHECK (tier_no > 0),
    kwh NUMERIC(14,3) NOT NULL CHECK (kwh >= 0),
    rate_fils NUMERIC(10,3) NOT NULL CHECK (rate_fils >= 0),
    amount_jd NUMERIC(14,3) NOT NULL CHECK (amount_jd >= 0),
    PRIMARY KEY(bill_id, line_no)
);

-- 17. Alert rules. The backend defines the types: KWH_LIMIT, BUDGET_JD, TIER_WARNING, ABOVE_FORECAST.
CREATE TABLE IF NOT EXISTS public.alert_rule (
    rule_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    meter_id BIGINT NOT NULL REFERENCES public.meter(meter_id) ON DELETE CASCADE,
    rule_type VARCHAR(50) NOT NULL,
    threshold_value NUMERIC(14,3) NOT NULL CHECK (threshold_value >= 0),
    is_active BOOLEAN NOT NULL DEFAULT TRUE
);

-- 18. Triggered alerts
CREATE TABLE IF NOT EXISTS public.alert (
    alert_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    rule_id BIGINT NOT NULL REFERENCES public.alert_rule(rule_id) ON DELETE CASCADE,
    alert_type VARCHAR(50) NOT NULL,
    observed_value NUMERIC(14,3) NOT NULL,
    expected_value NUMERIC(14,3),
    triggered_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- 19. At most one in-app notification per alert, matching the report.
CREATE TABLE IF NOT EXISTS public.notification (
    notification_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    user_id BIGINT NOT NULL REFERENCES public.app_user(user_id) ON DELETE CASCADE,
    alert_id BIGINT NOT NULL UNIQUE REFERENCES public.alert(alert_id) ON DELETE CASCADE,
    title TEXT NOT NULL,
    sent_at TIMESTAMPTZ,
    is_read BOOLEAN NOT NULL DEFAULT FALSE
);

-- 20. Optional reference appliance catalog
CREATE TABLE IF NOT EXISTS public.appliance_reference (
    ref_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    appliance_type VARCHAR(100) NOT NULL,
    brand VARCHAR(100),
    model VARCHAR(100),
    rated_power_w NUMERIC(12,3) NOT NULL CHECK (rated_power_w > 0)
);

-- 21. Household appliances; manual entries may omit ref_id.
CREATE TABLE IF NOT EXISTS public.appliance (
    appliance_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    meter_id BIGINT NOT NULL REFERENCES public.meter(meter_id) ON DELETE CASCADE,
    ref_id BIGINT REFERENCES public.appliance_reference(ref_id) ON DELETE SET NULL,
    appliance_type VARCHAR(100) NOT NULL,
    rated_power_w NUMERIC(12,3) NOT NULL CHECK (rated_power_w > 0),
    hours_per_day NUMERIC(5,2) NOT NULL CHECK (hours_per_day BETWEEN 0 AND 24)
);

-- 22. Phones that receive push notifications (Firebase Cloud Messaging tokens).
-- The same table as in backend/database/add_device_token.sql, for databases created before it was added here.
CREATE TABLE IF NOT EXISTS public.device_token (
    device_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    user_id BIGINT NOT NULL REFERENCES public.app_user(user_id) ON DELETE CASCADE,
    fcm_token VARCHAR(1000) NOT NULL UNIQUE,
    platform VARCHAR(10) NOT NULL CHECK (platform IN ('ANDROID', 'IOS')),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- 23. Meter simulator connection: one secret device key per meter (only its SHA-256 hash is kept).
-- The same table as in backend/database/add_meter_device.sql, for databases created before it was added here.
CREATE TABLE IF NOT EXISTS public.meter_device (
    meter_id BIGINT PRIMARY KEY REFERENCES public.meter(meter_id) ON DELETE CASCADE,
    key_hash CHAR(64) NOT NULL UNIQUE,
    key_hint VARCHAR(4) NOT NULL,
    key_created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    last_reading_at TIMESTAMPTZ
);

-- Readings: serialize changes per meter, then validate the entire sequence.
-- Also checks out-of-order inserts and edits, not just the latest reading.
CREATE OR REPLACE FUNCTION public.lock_reading_meter()
RETURNS TRIGGER LANGUAGE plpgsql AS $$
BEGIN
    IF TG_OP = 'UPDATE' AND NEW.meter_id <> OLD.meter_id THEN
        RAISE EXCEPTION 'A reading cannot be reassigned to another meter';
    END IF;
    PERFORM 1 FROM public.meter
        WHERE meter_id = CASE WHEN TG_OP = 'DELETE' THEN OLD.meter_id ELSE NEW.meter_id END
        FOR UPDATE;
    IF TG_OP = 'DELETE' THEN RETURN OLD; END IF;
    RETURN NEW;
END $$;

CREATE OR REPLACE FUNCTION public.validate_reading_sequence()
RETURNS TRIGGER LANGUAGE plpgsql AS $$
DECLARE target_meter BIGINT;
BEGIN
    target_meter := CASE WHEN TG_OP = 'DELETE' THEN OLD.meter_id ELSE NEW.meter_id END;
    IF EXISTS (
        SELECT 1 FROM (
            SELECT reading_kwh, is_replacement,
                lag(reading_kwh) OVER (ORDER BY reading_at) AS previous_kwh
            FROM public.reading WHERE meter_id = target_meter
        ) ordered_readings
        WHERE reading_kwh < previous_kwh AND NOT is_replacement
    ) THEN
        RAISE EXCEPTION 'Reading decreases without a meter replacement (meter %)', target_meter;
    END IF;
    RETURN NULL;
END $$;

CREATE OR REPLACE TRIGGER reading_lock_meter
    BEFORE INSERT OR UPDATE OR DELETE ON public.reading
    FOR EACH ROW EXECUTE FUNCTION public.lock_reading_meter();
CREATE OR REPLACE TRIGGER reading_check_sequence
    AFTER INSERT OR UPDATE OR DELETE ON public.reading
    FOR EACH ROW EXECUTE FUNCTION public.validate_reading_sequence();

-- Native exclusion constraint prevents overlapping published tariff periods,
-- including concurrent writes. Draft versions may overlap while being edited.
DO $$ BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM pg_constraint
        WHERE conrelid = 'public.tariff_version'::regclass
          AND conname = 'tariff_published_period_no_overlap'
    ) THEN
        ALTER TABLE public.tariff_version
        ADD CONSTRAINT tariff_published_period_no_overlap
        EXCLUDE USING gist (daterange(effective_from, effective_to, '[)') WITH &&)
        WHERE (status <> 'DRAFT');
    END IF;
END $$;

-- Ensure a notification belongs to the owner of the alerted meter.
CREATE OR REPLACE FUNCTION public.validate_notification_owner()
RETURNS TRIGGER LANGUAGE plpgsql AS $$
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM public.alert a
        JOIN public.alert_rule r ON r.rule_id = a.rule_id
        JOIN public.meter m ON m.meter_id = r.meter_id
        WHERE a.alert_id = NEW.alert_id AND m.user_id = NEW.user_id
    ) THEN
        RAISE EXCEPTION 'Notification recipient must own the alerted meter';
    END IF;
    RETURN NEW;
END $$;
CREATE OR REPLACE TRIGGER notification_check_owner
    BEFORE INSERT OR UPDATE ON public.notification
    FOR EACH ROW EXECUTE FUNCTION public.validate_notification_owner();

-- Indexes for foreign keys and common history queries
CREATE INDEX IF NOT EXISTS meter_user_idx ON public.meter(user_id);
CREATE INDEX IF NOT EXISTS meter_company_idx ON public.meter(company_id);
CREATE INDEX IF NOT EXISTS meter_category_idx ON public.meter(category_code);
CREATE INDEX IF NOT EXISTS meter_governorate_idx ON public.meter(gov_code);
CREATE INDEX IF NOT EXISTS bill_meter_period_idx ON public.bill_estimate(meter_id, period_start);
CREATE INDEX IF NOT EXISTS bill_version_idx ON public.bill_estimate(version_id);
CREATE INDEX IF NOT EXISTS bill_model_idx ON public.bill_estimate(model_id);
CREATE INDEX IF NOT EXISTS rule_meter_idx ON public.alert_rule(meter_id);
CREATE INDEX IF NOT EXISTS alert_rule_time_idx ON public.alert(rule_id, triggered_at DESC);
CREATE INDEX IF NOT EXISTS notification_user_idx ON public.notification(user_id);
CREATE INDEX IF NOT EXISTS appliance_meter_idx ON public.appliance(meter_id);
CREATE INDEX IF NOT EXISTS appliance_ref_idx ON public.appliance(ref_id);
CREATE INDEX IF NOT EXISTS device_token_user_idx ON public.device_token(user_id);

-- Reference categories from the supplied project report.
INSERT INTO public.subscriber_category
    (category_code, name_en, name_ar, has_fixed_deduction, apply_ceiling)
VALUES
    ('SUBSIDIZED','Subsidized','مدعوم',TRUE,TRUE),
    ('NON_SUBSIDIZED','Non-subsidized','غير مدعوم',FALSE,FALSE),
    ('SERVICE_METER','Service meter','عداد خدمات',FALSE,FALSE)
ON CONFLICT DO NOTHING;

-- The historical tariff below is copied from the supplied report (2022).
-- It is a DRAFT example, not a claim about today's legally applicable rates.
-- No sample users, plaintext passwords, meters, bills or model results are created.
DO $$
DECLARE tariff_id BIGINT;
BEGIN
    SELECT version_id INTO tariff_id FROM public.tariff_version
        WHERE name = 'EMRC 2022 - report example' ORDER BY version_id LIMIT 1;
    IF tariff_id IS NULL THEN
        INSERT INTO public.tariff_version(name, decision_ref, effective_from, status)
        VALUES ('EMRC 2022 - report example', 'Supplied VoltSight report, section 7.3',
            DATE '2022-04-01', 'DRAFT') RETURNING version_id INTO tariff_id;

        INSERT INTO public.tariff_tier
            (version_id, category_code, tier_no, lower_kwh, upper_kwh, rate_fils)
        VALUES
            (tariff_id,'SUBSIDIZED',1,0,300,50),
            (tariff_id,'SUBSIDIZED',2,300,600,100),
            (tariff_id,'SUBSIDIZED',3,600,NULL,200),
            (tariff_id,'SERVICE_METER',1,0,300,50),
            (tariff_id,'SERVICE_METER',2,300,600,100),
            (tariff_id,'SERVICE_METER',3,600,NULL,200),
            (tariff_id,'NON_SUBSIDIZED',1,0,1000,120),
            (tariff_id,'NON_SUBSIDIZED',2,1000,NULL,150);

        INSERT INTO public.subsidy_deduction
            (version_id, category_code, min_kwh, max_kwh, amount_jd)
        VALUES (tariff_id,'SUBSIDIZED',51,200,2.500),
               (tariff_id,'SUBSIDIZED',201,600,2.000);
    END IF;
END $$;

COMMIT;

-- Verification: the output should contain exactly these 23 expected tables.
SELECT table_name
FROM information_schema.tables
WHERE table_schema = 'public' AND table_type = 'BASE TABLE'
  AND table_name IN (
    'app_user','governorate','distribution_company','subscriber_category',
    'meter','household_profile','reading','daily_consumption','weather_daily',
    'tariff_version','tariff_tier','subsidy_deduction','other_charge','model_version',
    'bill_estimate','bill_line','alert_rule','alert','notification',
    'appliance_reference','appliance','device_token','meter_device')
ORDER BY table_name;

-- This file defines storage and constraints. The backend calculates daily consumption,
-- tier charges, subsidy/ceiling, forecasts and alerts, and checks a tariff before activation.
-- Next: run the scripts listed in database/README.md. Without them no meter can be added.

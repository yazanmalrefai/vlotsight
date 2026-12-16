-- FR-22: the phones that receive push notifications (Firebase Cloud Messaging tokens).
-- Run once in the voltsight database, AFTER create_voltsight_schema.sql. Safe to run again.
CREATE TABLE IF NOT EXISTS public.device_token (
    device_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    user_id BIGINT NOT NULL REFERENCES public.app_user(user_id) ON DELETE CASCADE,
    fcm_token VARCHAR(1000) NOT NULL UNIQUE,
    platform VARCHAR(10) NOT NULL CHECK (platform IN ('ANDROID', 'IOS')),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX IF NOT EXISTS device_token_user_idx ON public.device_token(user_id);

-- FR-09: the connection between a meter and the meter simulator (contract Sections 7.8 and 13A).
-- One secret device key per meter. Only its SHA-256 hash is kept, never the key itself.
-- Run once in the voltsight database, AFTER create_voltsight_schema.sql. Safe to run again.
CREATE TABLE IF NOT EXISTS public.meter_device (
    meter_id BIGINT PRIMARY KEY REFERENCES public.meter(meter_id) ON DELETE CASCADE,
    key_hash CHAR(64) NOT NULL UNIQUE,
    key_hint VARCHAR(4) NOT NULL,
    key_created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    last_reading_at TIMESTAMPTZ
);

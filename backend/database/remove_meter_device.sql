-- OPTIONAL. The meter simulator no longer uses device keys, so the table meter_device is not used any more.
-- The backend works with or without this table. Readings are in public.reading and are not touched.
-- Safe to run again.
DROP TABLE IF EXISTS public.meter_device;

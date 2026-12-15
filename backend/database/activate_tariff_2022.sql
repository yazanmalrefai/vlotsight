-- Activates the EMRC 2022 residential tariff from the analysis report (Section 2.3), so that bills can be calculated.
-- Run once in the voltsight database, AFTER create_voltsight_schema.sql, which adds this tariff as a DRAFT.
-- Safe to run again, and it does nothing when a tariff has already been published.
-- These are the rates of 1 April 2022; check for a newer decision before real use.
-- Meters that already have readings get their saved bills after their next reading.
-- (An administrator can do the same through the API, which also saves those bills immediately.)
UPDATE public.tariff_version
SET status = 'ACTIVE'
WHERE version_id = (SELECT MIN(version_id) FROM public.tariff_version WHERE name = 'EMRC 2022 - report example')
  AND NOT EXISTS (SELECT 1 FROM public.tariff_version WHERE status <> 'DRAFT');
